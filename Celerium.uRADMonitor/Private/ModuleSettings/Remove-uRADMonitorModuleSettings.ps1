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

            if ($PSCmdlet.ShouldProcess($ConfigPath, 'Remove the Celerium.uRADMonitor configuration folder')) {

                try {
                    Remove-Item -Path $ConfigPath -Recurse -Force -ErrorAction Stop
                }
                catch {
                    Write-Error "The Celerium.uRADMonitor configuration folder could not be removed from [ $ConfigPath ]: $($_.Exception.Message)"
                    return
                }

                if ($AndVariables) {
                    Remove-uRADMonitorAPIKey
                    Remove-uRADMonitorBaseURI
                }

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
