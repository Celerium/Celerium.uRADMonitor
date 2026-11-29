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
