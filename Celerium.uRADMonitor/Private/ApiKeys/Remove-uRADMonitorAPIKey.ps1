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
