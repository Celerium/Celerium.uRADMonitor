#Region '.\Private\ApiCalls\Invoke-uRADMonitorRequest.ps1' -1

function Invoke-uRADMonitorRequest {
<#
    .SYNOPSIS
        Makes an API request to uRADMonitor

    .DESCRIPTION
        The Invoke-uRADMonitorRequest cmdlet invokes an API request to the uRADMonitor REST API
        or to the local web server of a uRADMonitor unit

        This is an internal function that is used by all public functions

        API requests are authenticated with the X-User-id & X-User-hash headers that are built from
        the user ID & user key defined by Add-uRADMonitorAPIKey. The headers are never written to the
        verbose output, error messages, or the debug variable

        Local requests are sent to the unit with plain http & do not use any authentication

        GET requests to the API are read-only & are retried when the server is temporarily unavailable.
        Any other request is a write request and is never retried, local requests are never retried

    .PARAMETER Method
        Defines the type of API method to use

        Allowed values:
        'GET', 'POST', 'PUT', 'PATCH', 'DELETE'

    .PARAMETER ResourceURI
        Defines the resource uri (url) path to use when creating the API call

        The path is appended to the base URI defined by Add-uRADMonitorBaseURI

    .PARAMETER LocalUri
        Defines the full http uri of a uRADMonitor unit on the local network, such as http://172.22.10.50/j

        When used the base URI & the API credentials are not used

    .PARAMETER Data
        Optional object to send as the JSON request body

        A string is sent as is and must already be JSON, any other object is converted to JSON

    .PARAMETER TimeoutSec
        Defines how many seconds to wait for a response before the request fails

        Default value: 30

    .EXAMPLE
        Invoke-uRADMonitorRequest -ResourceURI '/devices'

        Returns the uRADMonitor units of the user that is defined by Add-uRADMonitorAPIKey

    .EXAMPLE
        Invoke-uRADMonitorRequest -ResourceURI '/devices/110000A6/temperature/3600'

        Returns the temperature measurements of the last hour of the unit with the ID 110000A6

    .EXAMPLE
        Invoke-uRADMonitorRequest -LocalUri 'http://172.22.10.50/j' -TimeoutSec 5

        Returns the local json data of a unit, no credentials are needed

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Invoke-uRADMonitorRequest.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Api')]
    [Alias('Invoke-URMRequest')]
    param (
        [Parameter()]
        [ValidateSet('GET', 'POST', 'PUT', 'PATCH', 'DELETE')]
        [string]$Method = 'GET',

        [Parameter(Mandatory = $true, ParameterSetName = 'Api')]
        [ValidateNotNullOrEmpty()]
        [string]$ResourceURI,

        [Parameter(Mandatory = $true, ParameterSetName = 'Local')]
        [ValidatePattern('^https?://')]
        [string]$LocalUri,

        [Parameter()]
        $Data,

        [Parameter()]
        [ValidateRange(1, 600)]
        [int]$TimeoutSec = 30
    )

    begin {

        $FunctionName   = $MyInvocation.MyCommand.Name
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

        $IsWrite        = $Method -ne 'GET'
        $RequestHeaders = @{ 'Accept' = 'application/json' }

        # The progress bar makes Invoke-WebRequest much slower in Windows PowerShell
        $ProgressPreference = 'SilentlyContinue'

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        if ($PSCmdlet.ParameterSetName -eq 'Local') {
            $TargetUri = $LocalUri
            $Target    = $LocalUri
        }
        else {

            $BaseURI = Get-uRADMonitorBaseURI -WarningAction SilentlyContinue
            if (-not $BaseURI) {
                throw "No base uri found, please run Add-uRADMonitorBaseURI to continue"
            }

            $UserId = Get-uRADMonitorAPIKey -UserId -WarningAction SilentlyContinue
            $ApiKey = Get-uRADMonitorAPIKey -AsPlainText -WarningAction SilentlyContinue
            if (-not $UserId -or -not $ApiKey) {
                throw "No user ID & user key found, please run Add-uRADMonitorAPIKey to continue"
            }

            $RequestHeaders['X-User-id']    = $UserId
            $RequestHeaders['X-User-hash']  = $ApiKey

            $TargetUri = $BaseURI + '/' + $ResourceURI.TrimStart('/')
            $Target    = $ResourceURI

        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $InvokeParams = @{
            Method          = $Method
            Uri             = $TargetUri
            Headers         = $RequestHeaders
            UserAgent       = $uRADMonitorModuleUserAgent
            TimeoutSec      = $TimeoutSec
            UseBasicParsing = $true
            ErrorAction     = 'Stop'
        }

        if ($PSBoundParameters.ContainsKey('Data')) {
            $InvokeParams.Body          = if ($Data -is [string]) { $Data } else { ConvertTo-Json -InputObject $Data -Depth 10 -Compress }
            $InvokeParams.ContentType   = 'application/json; charset=utf-8'
        }

        # Keeps the user key out of the debug variable
        $DebugParams = @{} + $InvokeParams
        $DebugParams.Headers = @{} + $RequestHeaders
        if ($DebugParams.Headers.ContainsKey('X-User-hash')) { $DebugParams.Headers['X-User-hash'] = '*******' }
        Set-Variable -Name $ParameterName -Value $DebugParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        $RetryCount = 0
        $RetryMax   = 3
        $Response   = $null

        while ($true) {

            try {

                $WebResponse = Invoke-WebRequest @InvokeParams

                # Windows PowerShell decodes responses without a charset as ISO-8859-1
                $Content    = [System.Text.Encoding]::UTF8.GetString($WebResponse.RawContentStream.ToArray())
                $Response   = if ($Content.TrimStart() -match '^[\{\[]') { $Content | ConvertFrom-Json } else { $Content }

                break

            }
            catch {

                $ErrorRecord    = $_
                $StatusCode     = $null
                $RetryAfter     = $null

                if ($ErrorRecord.Exception.Response) {
                    $StatusCode = [int]$ErrorRecord.Exception.Response.StatusCode
                    try {
                        $ResponseHeaders = $ErrorRecord.Exception.Response.Headers
                        if ($ResponseHeaders.GetType().Name -eq 'HttpResponseHeaders') {
                            if ($ResponseHeaders.RetryAfter.Delta) { $RetryAfter = [int]$ResponseHeaders.RetryAfter.Delta.TotalSeconds }
                        }
                        elseif ($ResponseHeaders['Retry-After']) { $RetryAfter = [int]$ResponseHeaders['Retry-After'] }
                    }
                    catch { Write-Verbose "[ $FunctionName ] - Unable to read the Retry-After header" }
                }

                $Detail = $ErrorRecord.Exception.Message
                if ($ErrorRecord.ErrorDetails.Message) { $Detail = "$($ErrorRecord.ErrorDetails.Message)".Trim() }

                # A write request is never sent again because it could be applied twice, a unit on the local network that does not respond is not retried
                $Retryable = (-not $IsWrite) -and ($PSCmdlet.ParameterSetName -eq 'Api') -and ( ( $null -eq $StatusCode ) -or ( $StatusCode -in 502, 503, 504 ) )
                $Code      = if ($StatusCode) { "[ $StatusCode ] " } else { '' }

                if (-not $Retryable) {
                    Write-Warning "The [ Invoke_uRADMonitorRequest_Parameters ] variable can provide extra details"
                    switch ($StatusCode) {
                        401     { throw "Invoke-uRADMonitorRequest : [ 401 ] Unauthorized, verify the user ID & user key - [ $Target ]" }
                        403     { throw "Invoke-uRADMonitorRequest : [ 403 ] Access denied, verify the user has access to the unit - [ $Target ]" }
                        429     { throw "Invoke-uRADMonitorRequest : [ 429 ] The uRADMonitor Shield rate limit was reached, reduce the polling interval$(if ($RetryAfter) { " & wait [ $RetryAfter ] seconds" }) - [ $Target ]" }
                        default { throw "Invoke-uRADMonitorRequest : $Code$Detail - [ $Target ]" }
                    }
                }

                $RetryCount++
                if ($RetryCount -ge $RetryMax) {
                    throw "Invoke-uRADMonitorRequest : Maximum retry attempts reached [ $RetryCount/$RetryMax ] - $Code$Detail - [ $Target ]"
                }

                $WaitTime = [Math]::Min( [Math]::Pow(2, $RetryCount) + (Get-Random -Minimum 0 -Maximum 5), 60 )
                if ($RetryAfter) { $WaitTime = [Math]::Min($RetryAfter, 120) }

                Write-Warning "Invoke-uRADMonitorRequest : ${Code}Retrying request [ $Target ] in [ $WaitTime ] seconds - Attempt [ $RetryCount/$RetryMax ]"
                Start-Sleep -Seconds $WaitTime

            }

        }

        # The API reports problems such as bad credentials with a 200 status code & {"error":"message"}
        $ResponseProperties = if ($Response -is [System.Management.Automation.PSCustomObject]) { @($Response.PSObject.Properties) } else { @() }
        if ($ResponseProperties.Count -eq 1 -and $ResponseProperties[0].Name -eq 'error') {
            throw "Invoke-uRADMonitorRequest : $($ResponseProperties[0].Value) - [ $Target ]"
        }

        return $Response

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Invoke-uRADMonitorRequest.ps1' 240
#Region '.\Private\ApiKeys\Add-uRADMonitorAPIKey.ps1' -1

function Add-uRADMonitorAPIKey {
<#
    .SYNOPSIS
        Sets your user ID & user key used to authenticate API calls

    .DESCRIPTION
        The Add-uRADMonitorAPIKey cmdlet sets the user ID & user key which are used to
        authenticate API calls made to uRADMonitor

        uRADMonitor authenticates a call with the X-User-id & X-User-hash HTTP headers
        Both values are displayed in the API tab of the uRADMonitor dashboard:
            https://www.uradmonitor.com/dashboard

        The user key is stored in memory as a SecureString, treat it like a password

    .PARAMETER UserId
        Defines the uRADMonitor user ID (sent as the X-User-id header)

    .PARAMETER ApiKey
        Plain text user key (sent as the X-User-hash header)

        If not defined the cmdlet will prompt you to enter the user key which
        will be stored as a SecureString

    .PARAMETER ApiKeySecureString
        Input a SecureString object containing the user key

    .EXAMPLE
        Add-uRADMonitorAPIKey -UserId 12345

        Prompts to enter in the user key which will be stored as a SecureString

    .EXAMPLE
        Add-uRADMonitorAPIKey -UserId 12345 -ApiKey 'a1b2c3d4'

        Converts the string to a SecureString and stores it in the global variable

    .EXAMPLE
        'a1b2c3d4' | Add-uRADMonitorAPIKey -UserId 12345

        The user key is passed in from the pipeline

    .EXAMPLE
        Add-uRADMonitorAPIKey -UserId 12345 -ApiKeySecureString (Read-Host -AsSecureString)

        Stores an existing SecureString object

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Add-uRADMonitorAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'AsPlainText')]
    [Alias('Set-uRADMonitorAPIKey', 'Add-URMAPIKey', 'Set-URMAPIKey')]
    Param (
        [Parameter(Mandatory = $true)]
        [ValidatePattern('^\d+$')]
        [string]$UserId,

        [Parameter(Mandatory = $false, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [AllowEmptyString()]
        [string]$ApiKey,

        [Parameter(Mandatory = $true, ParameterSetName = 'AsSecureString')]
        [ValidateNotNullOrEmpty()]
        [securestring]$ApiKeySecureString
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText'       {
                if ($ApiKey) {
                    $SecureString = ConvertTo-SecureString $ApiKey -AsPlainText -Force
                }
                else {
                    $SecureString = Read-Host -Prompt 'Please enter your user key' -AsSecureString
                }
            }

            'AsSecureString'    { $SecureString = $ApiKeySecureString }

        }

        Set-Variable -Name 'uRADMonitorModuleUserId'        -Value $UserId       -Option ReadOnly -Scope Global -Force
        Set-Variable -Name 'uRADMonitorModuleApiSecretKey'  -Value $SecureString -Option ReadOnly -Scope Global -Force

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Add-uRADMonitorAPIKey.ps1' 98
#Region '.\Private\ApiKeys\Get-uRADMonitorAPIKey.ps1' -1

function Get-uRADMonitorAPIKey {
<#
    .SYNOPSIS
        Gets the uRADMonitor user key or user ID

    .DESCRIPTION
        The Get-uRADMonitorAPIKey cmdlet gets the uRADMonitor user key (or user ID)
        from the global variables

        By default the user key is returned as a SecureString

    .PARAMETER AsPlainText
        Decrypt and return the user key in plain text

    .PARAMETER UserId
        Returns the user ID instead of the user key

    .EXAMPLE
        Get-uRADMonitorAPIKey

        Gets the user key and returns it as a SecureString

    .EXAMPLE
        Get-uRADMonitorAPIKey -AsPlainText

        Gets the user key and returns it as plain text

    .EXAMPLE
        Get-uRADMonitorAPIKey -UserId

        Returns the user ID that is stored with Add-uRADMonitorAPIKey

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Get-uRADMonitorAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [Alias('Get-URMAPIKey')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText,

        [Parameter(Mandatory = $false)]
        [switch]$UserId
    )

    begin {}

    process {

        try {

            if ($uRADMonitorModuleApiSecretKey) {

                if ($UserId) { return $uRADMonitorModuleUserId }

                if ($AsPlainText) {
                    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($uRADMonitorModuleApiSecretKey)
                    [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($BSTR)
                }
                else { $uRADMonitorModuleApiSecretKey }

            }
            else { Write-Warning "The uRADMonitor user key is not set. Run Add-uRADMonitorAPIKey to set the user ID & user key" }

        }
        catch {
            Write-Error $_
        }
        finally {
            if ($BSTR) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR) }
        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Get-uRADMonitorAPIKey.ps1' 82
#Region '.\Private\ApiKeys\Remove-uRADMonitorAPIKey.ps1' -1

function Remove-uRADMonitorAPIKey {
<#
    .SYNOPSIS
        Removes the user ID & user key from the global variables

    .DESCRIPTION
        The Remove-uRADMonitorAPIKey cmdlet removes the user ID & user key
        from the global variables

    .EXAMPLE
        Remove-uRADMonitorAPIKey

        Removes the user ID & user key from the global variables

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Remove-uRADMonitorAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    [Alias('Remove-URMAPIKey')]
    Param ()

    begin {}

    process {

        if ([bool]$uRADMonitorModuleApiSecretKey) {
            if ($PSCmdlet.ShouldProcess('uRADMonitorModuleApiSecretKey')) {
                Remove-Variable -Name 'uRADMonitorModuleApiSecretKey' -Scope Global -Force
                Remove-Variable -Name 'uRADMonitorModuleUserId' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning "The uRADMonitor user key is not set. Nothing to remove" }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Remove-uRADMonitorAPIKey.ps1' 43
#Region '.\Private\ApiKeys\Test-uRADMonitorAPIKey.ps1' -1

function Test-uRADMonitorAPIKey {
<#
    .SYNOPSIS
        Test the uRADMonitor user ID & user key

    .DESCRIPTION
        The Test-uRADMonitorAPIKey cmdlet tests the base URI & credentials that
        are defined by the Add-uRADMonitorBaseURI & Add-uRADMonitorAPIKey cmdlets

        Helpful when needing to validate general functionality or when using
        RMM deployment tools

        The test makes a single GET request to the /devices endpoint

        uRADMonitor reports bad credentials with a 200 status code & the message {"error":"Authentication failed"},
        in that case the StatusCode that is returned is 401

    .PARAMETER BaseURI
        Define the base URI for the uRADMonitor API connection

        By default the value used is the one defined by the
        Add-uRADMonitorBaseURI function

    .EXAMPLE
        Test-uRADMonitorAPIKey

        Tests the base URI & credentials that are defined by the
        Add-uRADMonitorBaseURI & Add-uRADMonitorAPIKey cmdlets

    .EXAMPLE
        Test-uRADMonitorAPIKey -BaseURI https://data2.uradmonitor.com/api/v1

        Tests the credentials that were defined by the Add-uRADMonitorAPIKey cmdlet
        against the redundant uRADMonitor server

        The full test uri in this example is:
            https://data2.uradmonitor.com/api/v1/devices

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Test-uRADMonitorAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Test')]
    [Alias('Test-URMAPIKey')]
    Param (
        [parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI = $uRADMonitorModuleBaseUri
    )

    begin {}

    process {

        if ([bool]$BaseURI -eq $false) {
            Write-Error "The base URI is not set. Please run the Add-uRADMonitorBaseURI cmdlet before running this function"
            return
        }

        $UserId = Get-uRADMonitorAPIKey -UserId -WarningAction SilentlyContinue
        $ApiKey = Get-uRADMonitorAPIKey -AsPlainText -WarningAction SilentlyContinue

        if (-not $UserId -or -not $ApiKey) {
            Write-Error "The user ID & user key are not set. Please run the Add-uRADMonitorAPIKey cmdlet before running this function"
            return
        }

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        $TargetUri = $BaseURI.TrimEnd('/') + '/devices'
        Write-Verbose "Testing credentials against [ $TargetUri ]"

        try {

            $Parameters = @{
                'Method'            = 'GET'
                'Uri'               = $TargetUri
                'Headers'           = @{ 'Accept' = 'application/json'; 'X-User-id' = $UserId; 'X-User-hash' = $ApiKey }
                'UserAgent'         = $uRADMonitorModuleUserAgent
                'UseBasicParsing'   = $true
            }

            $RestOutput = Invoke-WebRequest @Parameters -ErrorAction Stop

        }
        catch {

            # Windows PowerShell exposes StatusDescription, PowerShell Core exposes ReasonPhrase
            $Description = if ($PSEdition -eq 'Desktop') { $_.Exception.Response.StatusDescription } else { $_.Exception.Response.ReasonPhrase }

            [PSCustomObject]@{
                Method              = 'GET'
                StatusCode          = [int]$_.Exception.Response.StatusCode
                StatusDescription   = $Description
                Message             = $_.Exception.Message -replace [regex]::Escape($ApiKey), '*******'
                URI                 = $TargetUri
            }

        }
        finally {
            $Parameters = $null
        }

        if ($RestOutput) {

            # The API reports bad credentials with a 200 status code & {"error":"Authentication failed"}
            $ApiError = if ("$($RestOutput.Content)" -match '^\s*\{\s*"error"\s*:\s*"(?<Error>[^"]*)"\s*\}\s*$') { $Matches.Error }

            if ($ApiError) {

                $Unauthorized = $ApiError -match 'authenti'

                [PSCustomObject]@{
                    Method              = 'GET'
                    StatusCode          = if ($Unauthorized) { 401 } else { [int]$RestOutput.StatusCode }
                    StatusDescription   = if ($Unauthorized) { 'Unauthorized' } else { $RestOutput.StatusDescription }
                    Message             = $ApiError
                    URI                 = $TargetUri
                }

            }
            else {

                [PSCustomObject]@{
                    StatusCode          = [int]$RestOutput.StatusCode
                    StatusDescription   = $RestOutput.StatusDescription
                    URI                 = $TargetUri
                }

            }

        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Test-uRADMonitorAPIKey.ps1' 145
#Region '.\Private\BaseUri\Add-uRADMonitorBaseURI.ps1' -1

function Add-uRADMonitorBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the uRADMonitor API connection

    .DESCRIPTION
        The Add-uRADMonitorBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        The base URI includes the API version, the endpoint paths such as
        /devices are added by each function

        By default the main uRADMonitor server is used:
            https://data.uradmonitor.com/api/v1

        A redundant server is available at:
            https://data2.uradmonitor.com/api/v1

    .PARAMETER BaseURI
        Sets the base URI for the uRADMonitor API connection

        The base URI must be an absolute https url, a trailing slash is removed
        uRADMonitor requires every call to be encrypted with TLS

        Default value: https://data.uradmonitor.com/api/v1

    .EXAMPLE
        Add-uRADMonitorBaseURI

        The base URI will use https://data.uradmonitor.com/api/v1

    .EXAMPLE
        Add-uRADMonitorBaseURI -BaseURI 'https://data2.uradmonitor.com/api/v1/'

        The base URI will use https://data2.uradmonitor.com/api/v1

    .EXAMPLE
        'https://data.uradmonitor.com/api/v1' | Add-uRADMonitorBaseURI

        The base URI is passed in from the pipeline

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Add-uRADMonitorBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'CustomUri')]
    [Alias('Set-uRADMonitorBaseURI', 'Add-URMBaseURI', 'Set-URMBaseURI')]
    Param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI = 'https://data.uradmonitor.com/api/v1'
    )

    begin {}

    process {

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseURI.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseURI ] is not valid, it must be an absolute https url such as https://data.uradmonitor.com/api/v1"
        }

        $NormalizedUri = $ParsedUri.GetLeftPart([System.UriPartial]::Path).TrimEnd('/')

        Write-Verbose "Using URI: [ $NormalizedUri ]"
        Set-Variable -Name 'uRADMonitorModuleBaseUri' -Value $NormalizedUri -Option ReadOnly -Scope Global -Force

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Add-uRADMonitorBaseURI.ps1' 76
#Region '.\Private\BaseUri\Get-uRADMonitorBaseURI.ps1' -1

function Get-uRADMonitorBaseURI {
<#
    .SYNOPSIS
        Shows the uRADMonitor base URI

    .DESCRIPTION
        The Get-uRADMonitorBaseURI cmdlet shows the uRADMonitor base URI from
        the global variable

    .EXAMPLE
        Get-uRADMonitorBaseURI

        Shows the uRADMonitor base URI value defined in the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Get-uRADMonitorBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [Alias('Get-URMBaseURI')]
    Param ()

    begin {}

    process {

        if ([bool]$uRADMonitorModuleBaseUri) { $uRADMonitorModuleBaseUri }
        else { Write-Warning "The uRADMonitor base URI is not set. Run Add-uRADMonitorBaseURI to set the base URI." }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Get-uRADMonitorBaseURI.ps1' 38
#Region '.\Private\BaseUri\Remove-uRADMonitorBaseURI.ps1' -1

function Remove-uRADMonitorBaseURI {
<#
    .SYNOPSIS
        Removes the uRADMonitor base URI global variable

    .DESCRIPTION
        The Remove-uRADMonitorBaseURI cmdlet removes the uRADMonitor base URI from
        the global variable

    .EXAMPLE
        Remove-uRADMonitorBaseURI

        Removes the uRADMonitor base URI value from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Remove-uRADMonitorBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    [Alias('Remove-URMBaseURI')]
    Param ()

    begin {}

    process {

        switch ([bool]$uRADMonitorModuleBaseUri) {

            $true   {
                if ($PSCmdlet.ShouldProcess('uRADMonitorModuleBaseUri')) {
                    Remove-Variable -Name 'uRADMonitorModuleBaseUri' -Scope Global -Force
                }
            }
            $false  { Write-Warning "The uRADMonitor base URI variable is not set. Nothing to remove" }

        }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Remove-uRADMonitorBaseURI.ps1' 46
#Region '.\Private\ModuleSettings\Export-uRADMonitorModuleSettings.ps1' -1

function Export-uRADMonitorModuleSettings {
<#
    .SYNOPSIS
        Exports the uRADMonitor BaseURI & API configuration information to file

    .DESCRIPTION
        The Export-uRADMonitorModuleSettings cmdlet exports the uRADMonitor BaseURI, user ID, & user key
        configuration information to file

        Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your user key
        in a format that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
        This means that you cannot copy your configuration file to another computer or user account and expect it to work

        On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the URADMONITOR_BASE_URI,
        URADMONITOR_USER_ID, & URADMONITOR_USER_KEY environment variables or a secret store instead

    .PARAMETER ConfigPath
        Define the location to store the uRADMonitor configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.uRADMonitor

    .PARAMETER ConfigFile
        Define the name of the uRADMonitor configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-uRADMonitorModuleSettings

        Validates that the BaseURI, user ID, & user key are set then exports their values
        to the current user's uRADMonitor configuration file located at:
            $env:USERPROFILE\Celerium.uRADMonitor\config.psd1

    .EXAMPLE
        Export-uRADMonitorModuleSettings -ConfigPath C:\Celerium.uRADMonitor -ConfigFile MyConfig.psd1

        Validates that the BaseURI, user ID, & user key are set then exports their values
        to the current user's uRADMonitor configuration file located at:
            C:\Celerium.uRADMonitor\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Export-uRADMonitorModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    [Alias('Export-URMModuleSettings')]
    Param (
        [Parameter()]
        [string]$ConfigPath = $(Join-Path -Path $Home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.uRADMonitor"}else{".Celerium.uRADMonitor"}) ),

        [Parameter()]
        [string]$ConfigFile = 'config.psd1'
    )

    begin {}

    process {

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            Write-Verbose "Secrets are stored using the Windows Data Protection API (DPAPI)"
        }
        else {
            Write-Warning "DPAPI provides user context encryption in Windows but NOT in other operating systems like Linux or UNIX. It is recommended to use the URADMONITOR_BASE_URI, URADMONITOR_USER_ID, & URADMONITOR_USER_KEY environment variables or a more secure & cross-platform storage method"
        }

        $ConfigFullPath = Join-Path -Path $ConfigPath -ChildPath $ConfigFile

        $GlobalModuleVariables = @('uRADMonitorModuleBaseUri', 'uRADMonitorModuleUserId', 'uRADMonitorModuleApiSecretKey')

        $MissingVariables = foreach ($GlobalVariable in $GlobalModuleVariables) {
            if (-not (Get-Variable -Name $GlobalVariable -ErrorAction SilentlyContinue)) { $GlobalVariable }
        }

        if ($MissingVariables) {
            throw "Failed to export uRADMonitor Module settings, the required module variables [ $($MissingVariables -join ', ') ] are not set"
        }

        $SecureString = $uRADMonitorModuleApiSecretKey | ConvertFrom-SecureString

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $ConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor "Hidden" }
        }
        else {
            New-Item -Path $ConfigPath -ItemType Directory -Force > $null
        }

@"
@{
    uRADMonitorModuleBaseUri         = '$($uRADMonitorModuleBaseUri -replace "'","''")'
    uRADMonitorModuleUserId          = '$($uRADMonitorModuleUserId -replace "'","''")'
    uRADMonitorModuleApiSecretKey    = '$SecureString'
}
"@ | Out-File -FilePath $ConfigFullPath -Force -Encoding utf8

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Export-uRADMonitorModuleSettings.ps1' 105
#Region '.\Private\ModuleSettings\Get-uRADMonitorModuleSettings.ps1' -1

function Get-uRADMonitorModuleSettings {
<#
    .SYNOPSIS
        Gets the saved uRADMonitor configuration settings

    .DESCRIPTION
        The Get-uRADMonitorModuleSettings cmdlet gets the saved uRADMonitor configuration settings
        from the local system

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.uRADMonitor

    .PARAMETER ConfigPath
        Define the location of the uRADMonitor configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.uRADMonitor

    .PARAMETER ConfigFile
        Define the name of the uRADMonitor configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the uRADMonitor configuration file

    .EXAMPLE
        Get-uRADMonitorModuleSettings

        Gets the contents of the configuration file that was created with the
        Export-uRADMonitorModuleSettings

        The default location of the uRADMonitor configuration file is:
            $env:USERPROFILE\Celerium.uRADMonitor\config.psd1

    .EXAMPLE
        Get-uRADMonitorModuleSettings -ConfigPath C:\Celerium.uRADMonitor -ConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file from the defined location in the default editor

        The location of the uRADMonitor configuration file in this example is:
            C:\Celerium.uRADMonitor\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Get-uRADMonitorModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [Alias('Get-URMModuleSettings')]
    Param (
        [Parameter()]
        [string]$ConfigPath = $(Join-Path -Path $Home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.uRADMonitor"}else{".Celerium.uRADMonitor"}) ),

        [Parameter()]
        [string]$ConfigFile = 'config.psd1',

        [Parameter()]
        [switch]$OpenConfigFile
    )

    begin {
        $ConfigFullPath = Join-Path -Path $ConfigPath -ChildPath $ConfigFile
    }

    process {

        if (Test-Path -Path $ConfigFullPath) {

            if ($OpenConfigFile) {
                Invoke-Item -Path $ConfigFullPath
            }
            else {
                Import-LocalizedData -BaseDirectory $ConfigPath -FileName $ConfigFile
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $ConfigFullPath ]"
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Get-uRADMonitorModuleSettings.ps1' 90
#Region '.\Private\ModuleSettings\Import-uRADMonitorModuleSettings.ps1' -1

function Import-uRADMonitorModuleSettings {
<#
    .SYNOPSIS
        Imports the uRADMonitor BaseURI & API configuration information to the current session

    .DESCRIPTION
        The Import-uRADMonitorModuleSettings cmdlet imports the uRADMonitor BaseURI & API configuration
        information stored in the uRADMonitor configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.uRADMonitor

        The URADMONITOR_BASE_URI, URADMONITOR_USER_ID, & URADMONITOR_USER_KEY environment variables
        are also supported and take precedence over the values stored in the configuration file

        The older URADMONITOR_API_KEY environment variable is still accepted when URADMONITOR_USER_KEY is not set

        When no base URI is configured the main uRADMonitor server is used:
            https://data.uradmonitor.com/api/v1

    .PARAMETER ConfigPath
        Define the location of the uRADMonitor configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.uRADMonitor

    .PARAMETER ConfigFile
        Define the name of the uRADMonitor configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-uRADMonitorModuleSettings

        Validates that the configuration file created with the Export-uRADMonitorModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the uRADMonitor configuration file is:
            $env:USERPROFILE\Celerium.uRADMonitor\config.psd1

    .EXAMPLE
        Import-uRADMonitorModuleSettings -ConfigPath C:\Celerium.uRADMonitor -ConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-uRADMonitorModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the uRADMonitor configuration file in this example is:
            C:\Celerium.uRADMonitor\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Import-uRADMonitorModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    [Alias('Import-URMModuleSettings')]
    Param (
        [Parameter()]
        [string]$ConfigPath = $(Join-Path -Path $Home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.uRADMonitor"}else{".Celerium.uRADMonitor"}) ),

        [Parameter()]
        [string]$ConfigFile = 'config.psd1'
    )

    begin {

        $ConfigFullPath = Join-Path -Path $ConfigPath -ChildPath $ConfigFile

        $ModuleVersion = if ($MyInvocation.MyCommand.Module.Version) { $MyInvocation.MyCommand.Module.Version.ToString() } else { '1.0.0' }

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.uRADMonitor/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.uRADMonitor/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.uRADMonitor/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

    }

    process {

        Set-Variable -Name 'uRADMonitorModuleUserAgent' -Value $UserAgent -Scope Global -Force

        if (Test-Path -Path $ConfigFullPath) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $ConfigFullPath -ErrorAction Stop

                if ($TempConfig.uRADMonitorModuleBaseUri) {
                    Set-Variable -Name 'uRADMonitorModuleBaseUri' -Value $TempConfig.uRADMonitorModuleBaseUri -Option ReadOnly -Scope Global -Force
                }

                if ($TempConfig.uRADMonitorModuleApiSecretKey -and $TempConfig.uRADMonitorModuleUserId) {
                    $SecretKey = ConvertTo-SecureString $TempConfig.uRADMonitorModuleApiSecretKey
                    Set-Variable -Name 'uRADMonitorModuleUserId'        -Value "$($TempConfig.uRADMonitorModuleUserId)" -Option ReadOnly -Scope Global -Force
                    Set-Variable -Name 'uRADMonitorModuleApiSecretKey'  -Value $SecretKey -Option ReadOnly -Scope Global -Force
                }

                Write-Verbose "Celerium.uRADMonitor Module configuration loaded successfully from [ $ConfigFullPath ]"
            }
            catch {
                Write-Warning "The Celerium.uRADMonitor Module configuration at [ $ConfigFullPath ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                Remove-Variable -Name 'TempConfig' -ErrorAction SilentlyContinue
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $ConfigFullPath ] run Add-uRADMonitorAPIKey to get started"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:URADMONITOR_BASE_URI) {
            try { Add-uRADMonitorBaseURI -BaseURI $env:URADMONITOR_BASE_URI }
            catch { Write-Warning "The URADMONITOR_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        # The main uRADMonitor server is used when nothing else is configured
        if (-not (Get-Variable -Name 'uRADMonitorModuleBaseUri' -Scope Global -ErrorAction SilentlyContinue)) {
            Add-uRADMonitorBaseURI
        }

        # URADMONITOR_API_KEY is the older name of URADMONITOR_USER_KEY
        $EnvUserKey = if ($env:URADMONITOR_USER_KEY) { $env:URADMONITOR_USER_KEY } else { $env:URADMONITOR_API_KEY }

        if ($env:URADMONITOR_USER_ID -and $EnvUserKey) {
            try { Add-uRADMonitorAPIKey -UserId $env:URADMONITOR_USER_ID -ApiKey $EnvUserKey }
            catch { Write-Warning "The URADMONITOR_USER_ID environment variable is not valid - $($_.Exception.Message)" }
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Import-uRADMonitorModuleSettings.ps1' 139
#Region '.\Private\ModuleSettings\Initialize-uRADMonitorModuleSettings.ps1' -1

#Used to auto load either baseline settings or saved configurations when the module is imported
Import-uRADMonitorModuleSettings -Verbose:$false
#EndRegion '.\Private\ModuleSettings\Initialize-uRADMonitorModuleSettings.ps1' 3
#Region '.\Private\ModuleSettings\Remove-uRADMonitorModuleSettings.ps1' -1

function Remove-uRADMonitorModuleSettings {
<#
    .SYNOPSIS
        Removes the stored uRADMonitor configuration folder

    .DESCRIPTION
        The Remove-uRADMonitorModuleSettings cmdlet removes the uRADMonitor folder and its files
        This cmdlet also has the option to remove sensitive uRADMonitor variables as well

        By default configuration files are stored in the following location and will be removed:
            $env:USERPROFILE\Celerium.uRADMonitor

    .PARAMETER ConfigPath
        Define the location of the uRADMonitor configuration folder

        By default the configuration folder is located at:
            $env:USERPROFILE\Celerium.uRADMonitor

    .PARAMETER AndVariables
        Define if sensitive uRADMonitor variables should be removed as well

        By default the variables are not removed

    .EXAMPLE
        Remove-uRADMonitorModuleSettings

        Checks to see if the default configuration folder exists and removes it if it does

        The default location of the uRADMonitor configuration folder is:
            $env:USERPROFILE\Celerium.uRADMonitor

    .EXAMPLE
        Remove-uRADMonitorModuleSettings -ConfigPath C:\Celerium.uRADMonitor -AndVariables

        Checks to see if the defined configuration folder exists and removes it if it does
        If sensitive uRADMonitor variables exist then they are removed as well

        The location of the uRADMonitor configuration folder in this example is:
            C:\Celerium.uRADMonitor

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Remove-uRADMonitorModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    [Alias('Remove-URMModuleSettings')]
    Param (
        [Parameter()]
        [string]$ConfigPath = $(Join-Path -Path $Home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.uRADMonitor"}else{".Celerium.uRADMonitor"}) ),

        [Parameter()]
        [switch]$AndVariables
    )

    begin {}

    process {

        if (Test-Path -Path $ConfigPath) {

            Remove-Item -Path $ConfigPath -Recurse -Force -WhatIf:$WhatIfPreference

            if ($AndVariables) {
                Remove-uRADMonitorAPIKey
                Remove-uRADMonitorBaseURI
            }

            if ($WhatIfPreference -eq $false) {

                if (-not (Test-Path -Path $ConfigPath)) {
                    Write-Output "The Celerium.uRADMonitor configuration folder has been removed successfully from [ $ConfigPath ]"
                }
                else {
                    Write-Error "The Celerium.uRADMonitor configuration folder could not be removed from [ $ConfigPath ]"
                }

            }

        }
        else {
            Write-Warning "No configuration folder found at [ $ConfigPath ]"
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Remove-uRADMonitorModuleSettings.ps1' 92
#Region '.\Public\Devices\Get-uRADMonitorDevice.ps1' -1

function Get-uRADMonitorDevice {
<#
    .SYNOPSIS
        Gets the uRADMonitor units of the user

    .DESCRIPTION
        The Get-uRADMonitorDevice cmdlet invokes the GET method of the /devices endpoint (devices)

        Returns the summary of every uRADMonitor unit the user is either the owner of or has
        global access to, including the location, the status, & the last (last_XX) and average (avg_XX)
        value of every sensor

        Fetching only this list & using the last_XX values is the recommended method to get data
        as it uses the least amount of uRADMonitor server resources

        The unix timestamps timefirst & timelast are also returned as the UTC dates
        TimeFirstUtc & TimeLastUtc, use -Raw to return the response as is

    .PARAMETER DeviceId
        Defines the ID of the units to return, such as 110000A6

        The filter is applied to the response, wildcards such as 11* are supported
        Multiple IDs can be defined

    .PARAMETER Raw
        Returns the response of the API as is

    .EXAMPLE
        Get-uRADMonitorDevice

        Returns every uRADMonitor unit of the user

    .EXAMPLE
        Get-uRADMonitorDevice -DeviceId 110000A6

        Returns only the unit with the ID 110000A6

    .EXAMPLE
        Get-uRADMonitorDevice | Where-Object { $_.status -eq 1 } | Select-Object id, city, last_temperature

        Returns the online units with their last temperature

    .NOTES
        Endpoint : GET /devices

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Devices/Get-uRADMonitorDevice.html
#>

    [CmdletBinding()]
    [Alias('Get-URMDevice')]
    param (
        [Parameter(Mandatory = $false)]
        [Alias('Id')]
        [string[]]$DeviceId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName = $MyInvocation.MyCommand.Name

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Devices = @(Invoke-uRADMonitorRequest -Method GET -ResourceURI '/devices')

        if ($DeviceId) {
            $Devices = @($Devices | Where-Object { $Device = $_; $DeviceId | Where-Object { "$($Device.id)" -like $_ } })
        }

        if ($Raw) { return $Devices }

        foreach ($Device in $Devices) {

            foreach ($Property in 'timefirst', 'timelast') {
                if ($Device.PSObject.Properties[$Property] -and "$($Device.$Property)" -match '^\d+$') {
                    $Name = if ($Property -eq 'timefirst') { 'TimeFirstUtc' } else { 'TimeLastUtc' }
                    $Utc  = [DateTimeOffset]::FromUnixTimeSeconds([int64]$Device.$Property).UtcDateTime
                    $Device | Add-Member -NotePropertyName $Name -NotePropertyValue $Utc -Force
                }
            }

            $Device

        }

    }

    end {}

}
#EndRegion '.\Public\Devices\Get-uRADMonitorDevice.ps1' 98
#Region '.\Public\Devices\Get-uRADMonitorDeviceSensor.ps1' -1

function Get-uRADMonitorDeviceSensor {
<#
    .SYNOPSIS
        Gets the sensors of a uRADMonitor unit

    .DESCRIPTION
        The Get-uRADMonitorDeviceSensor cmdlet invokes the GET method of the /devices/{id} endpoint (devices/[ID])

        Returns the list of sensors that are supported by the unit including the unit of measure,
        the special sensor name "all" can be used with Get-uRADMonitorDeviceData to get every sensor at once

    .PARAMETER DeviceId
        Defines the ID of the unit, such as 110000A6

    .PARAMETER Raw
        Returns the response of the API as is

    .EXAMPLE
        Get-uRADMonitorDeviceSensor -DeviceId 110000A6

        Returns the sensors of the unit with the ID 110000A6

    .EXAMPLE
        Get-uRADMonitorDevice | Get-uRADMonitorDeviceSensor

        Returns the sensors of every unit of the user

    .NOTES
        Endpoint : GET /devices/{id}

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Devices/Get-uRADMonitorDeviceSensor.html
#>

    [CmdletBinding()]
    [Alias('Get-URMDeviceSensor')]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('Id')]
        [ValidatePattern('^[0-9A-Za-z]{1,16}$')]
        [string]$DeviceId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName = $MyInvocation.MyCommand.Name

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Response = Invoke-uRADMonitorRequest -Method GET -ResourceURI ('/devices/' + [System.Uri]::EscapeDataString($DeviceId))

        if ($Raw) { return $Response }

        foreach ($Sensor in $Response.PSObject.Properties) {

            $Description = @($Sensor.Value)

            [PSCustomObject]@{
                DeviceId    = $DeviceId
                Sensor      = $Sensor.Name
                Name        = $Description[0]
                Unit        = if ($Description.Count -gt 1) { $Description[1] } else { $null }
            }

        }

    }

    end {}

}
#EndRegion '.\Public\Devices\Get-uRADMonitorDeviceSensor.ps1' 79
#Region '.\Public\Local\Get-uRADMonitorLocalData.ps1' -1

function Get-uRADMonitorLocalData {
<#
    .SYNOPSIS
        Gets the local data of a uRADMonitor unit

    .DESCRIPTION
        The Get-uRADMonitorLocalData cmdlet gets the json data that a uRADMonitor unit serves
        from its own web server on the local network (http://<IPAddress>/j)

        The uRADMonitor API & its credentials are not used, no authentication is required

        Example of the response of a unit:
            {"data":{"id":"110000A6","type":"1","detector":"SBM20","cpm":16,"temperature":8.50,"uptime":4240269}}

        The properties of data are returned together with the IPAddress that was used, use -Raw
        to return the response of the unit as is

    .PARAMETER IPAddress
        Defines the IP address (or the host name) of the unit

        Multiple units can be defined or passed in from the pipeline

    .PARAMETER TimeoutSec
        Defines how many seconds to wait for the unit to respond

        Default value: 10

    .PARAMETER Raw
        Returns the response of the unit as is

    .EXAMPLE
        Get-uRADMonitorLocalData -IPAddress 172.22.10.50

        Returns the local data of the unit at 172.22.10.50

    .EXAMPLE
        '172.22.10.50', '172.22.10.51' | Get-uRADMonitorLocalData

        Returns the local data of multiple units

    .EXAMPLE
        Get-uRADMonitorLocalData -IPAddress 172.22.10.50 -Raw

        Returns the response of the unit as is

    .NOTES
        Endpoint : GET http://<IPAddress>/j

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Local/Get-uRADMonitorLocalData.html
#>

    [CmdletBinding()]
    [Alias('Get-URMLocalData')]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('ComputerName', 'HostName')]
        [ValidateScript({
            if ([System.Uri]::CheckHostName($_) -eq [System.UriHostNameType]::Unknown) { throw "[ $_ ] is not a valid IP address or host name" }
            $true
        })]
        [string[]]$IPAddress,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 600)]
        [int]$TimeoutSec = 10,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName = $MyInvocation.MyCommand.Name

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        foreach ($Address in $IPAddress) {

            # An IPv6 address must be wrapped in brackets to be part of a uri
            $UriHost = if ([System.Uri]::CheckHostName($Address) -eq [System.UriHostNameType]::IPv6) { '[' + $Address.Trim('[', ']') + ']' } else { $Address }

            try {
                $Response = Invoke-uRADMonitorRequest -Method GET -LocalUri "http://$UriHost/j" -TimeoutSec $TimeoutSec
            }
            catch {
                Write-Error "Unable to get the local data of [ $Address ] - $($_.Exception.Message)"
                continue
            }

            if ($Raw) { $Response; continue }

            if (-not $Response.PSObject.Properties['data']) {
                Write-Error "The response of [ $Address ] is not valid uRADMonitor local data"
                continue
            }

            $Result = [ordered]@{ IPAddress = $Address }
            foreach ($Property in $Response.data.PSObject.Properties) { $Result[$Property.Name] = $Property.Value }

            [PSCustomObject]$Result

        }

    }

    end {}

}
#EndRegion '.\Public\Local\Get-uRADMonitorLocalData.ps1' 114
#Region '.\Public\Measurements\Get-uRADMonitorDeviceData.ps1' -1

function Get-uRADMonitorDeviceData {
<#
    .SYNOPSIS
        Gets the measurements of a uRADMonitor unit

    .DESCRIPTION
        The Get-uRADMonitorDeviceData cmdlet invokes the GET method of the
        /devices/{id}/{sensor}/{startinterval}/{stopinterval} endpoint

        Returns the measurements of one sensor (or every sensor with the special sensor name "all")
        for a period of time. The period is defined with either the number of seconds from now
        (StartInterval & StopInterval) or with dates (StartTime & EndTime)

        An empty result is returned when the unit has no data for the period

        uRADMonitor limits the period to 2 months for a single sensor & to 24 hours for "all" sensors
        Every call counts towards the hourly & daily limits of the uRADMonitor Shield

        The unix timestamp time is also returned as the UTC date DateTimeUtc & the DeviceId is added to
        every measurement, use -Raw to return the response as is

    .PARAMETER DeviceId
        Defines the ID of the unit, such as 110000A6

    .PARAMETER Sensor
        Defines the name of the sensor, such as temperature, humidity, co2, or pm25
        Use Get-uRADMonitorDeviceSensor to list the sensors of a unit

        The special sensor name "all" returns every sensor of the unit

        Default value: all

    .PARAMETER StartInterval
        Defines the number of seconds from now to get data from

        Example: 3600 returns the data of the last hour

    .PARAMETER StopInterval
        Defines the number of seconds from now to get data to, it must be smaller than the StartInterval

        When not defined the current moment is used

    .PARAMETER StartTime
        Defines the date to get data from, it is converted to the number of seconds from now

    .PARAMETER EndTime
        Defines the date to get data to, it is converted to the number of seconds from now

        When not defined the current moment is used

    .PARAMETER Raw
        Returns the response of the API as is

    .EXAMPLE
        Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor temperature -StartInterval 3600

        Returns the temperature measurements of the last hour

    .EXAMPLE
        Get-uRADMonitorDeviceData -DeviceId 110000A6 -StartInterval 7200 -StopInterval 3600

        Returns the measurements of every sensor between 2 hours ago & 1 hour ago

    .EXAMPLE
        Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor cpm -StartTime (Get-Date).AddDays(-1)

        Returns the measurements of the last day

    .EXAMPLE
        Get-uRADMonitorDevice | Get-uRADMonitorDeviceData -Sensor temperature -StartInterval 600

        Returns the temperature measurements of the last 10 minutes of every unit of the user

    .NOTES
        Endpoint : GET /devices/{id}/{sensor}/{startinterval}/{stopinterval}

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Measurements/Get-uRADMonitorDeviceData.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Interval')]
    [Alias('Get-URMDeviceData')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('Id')]
        [ValidatePattern('^[0-9A-Za-z]{1,16}$')]
        [string]$DeviceId,

        [Parameter(Mandatory = $false, Position = 1)]
        [ValidatePattern('^[0-9A-Za-z_]{1,32}$')]
        [string]$Sensor = 'all',

        [Parameter(Mandatory = $true, ParameterSetName = 'Interval')]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$StartInterval,

        [Parameter(Mandatory = $false, ParameterSetName = 'Interval')]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$StopInterval,

        [Parameter(Mandatory = $true, ParameterSetName = 'DateRange')]
        [datetime]$StartTime,

        [Parameter(Mandatory = $false, ParameterSetName = 'DateRange')]
        [datetime]$EndTime,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName = $MyInvocation.MyCommand.Name

        # Seconds between now & a moment in the past
        function ConvertTo-SecondsAgo {
            param ([datetime]$Date)
            return [int][Math]::Max(0, [Math]::Ceiling(([datetime]::UtcNow - $Date.ToUniversalTime()).TotalSeconds))
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        if ($PSCmdlet.ParameterSetName -eq 'DateRange') {
            $Start  = ConvertTo-SecondsAgo -Date $StartTime
            $Stop   = if ($PSBoundParameters.ContainsKey('EndTime')) { ConvertTo-SecondsAgo -Date $EndTime } else { 0 }
        }
        else {
            $Start  = $StartInterval
            $Stop   = if ($PSBoundParameters.ContainsKey('StopInterval')) { $StopInterval } else { 0 }
        }

        if ($Start -le $Stop) {
            throw "The start of the period must be before the end of the period - Start [ $Start ] seconds ago, End [ $Stop ] seconds ago"
        }

        $MaxDays = if ($Sensor -eq 'all') { 1 } else { 60 }
        if (($Start - $Stop) -gt ($MaxDays * 86400)) {
            Write-Warning "uRADMonitor only returns up to $MaxDays day(s) of data for the sensor [ $Sensor ], the request is likely to fail or to be incomplete"
        }

        $ResourceUri = '/devices/{0}/{1}/{2}' -f [System.Uri]::EscapeDataString($DeviceId), [System.Uri]::EscapeDataString($Sensor), $Start
        if ($Stop -gt 0) { $ResourceUri += "/$Stop" }

        $Measurements = @(Invoke-uRADMonitorRequest -Method GET -ResourceURI $ResourceUri)

        if ($Raw) { return $Measurements }

        foreach ($Measurement in $Measurements) {

            $Measurement | Add-Member -NotePropertyName 'DeviceId' -NotePropertyValue $DeviceId -Force

            if ($Measurement.PSObject.Properties['time'] -and "$($Measurement.time)" -match '^\d+$') {
                $Utc = [DateTimeOffset]::FromUnixTimeSeconds([int64]$Measurement.time).UtcDateTime
                $Measurement | Add-Member -NotePropertyName 'DateTimeUtc' -NotePropertyValue $Utc -Force
            }

            $Measurement

        }

    }

    end {}

}
#EndRegion '.\Public\Measurements\Get-uRADMonitorDeviceData.ps1' 170

