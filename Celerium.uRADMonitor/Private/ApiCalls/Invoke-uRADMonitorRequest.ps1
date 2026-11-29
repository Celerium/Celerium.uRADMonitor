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
