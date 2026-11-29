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
