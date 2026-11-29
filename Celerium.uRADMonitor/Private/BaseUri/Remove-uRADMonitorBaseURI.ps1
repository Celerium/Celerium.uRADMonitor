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
