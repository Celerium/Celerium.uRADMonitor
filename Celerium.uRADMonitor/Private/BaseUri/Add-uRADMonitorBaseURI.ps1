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
