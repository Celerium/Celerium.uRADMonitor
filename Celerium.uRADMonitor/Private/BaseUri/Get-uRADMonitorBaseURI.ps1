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
