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
