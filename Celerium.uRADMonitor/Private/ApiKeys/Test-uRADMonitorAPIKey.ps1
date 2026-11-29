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
