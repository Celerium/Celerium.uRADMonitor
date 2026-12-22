<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: ModuleSettings.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the uRADMonitor module settings functions

.DESCRIPTION
    Pester tests for Export-uRADMonitorModuleSettings, Import-uRADMonitorModuleSettings,
    Get-uRADMonitorModuleSettings, & Remove-uRADMonitorModuleSettings

    The configuration files are only written to the Pester TestDrive

.PARAMETER ModuleName
    The name of the local module to import

    Default value: Celerium.uRADMonitor

.PARAMETER Version
    The version of the local module to import

    If the 'buildTarget' is set to 'built' this parameter is also used to find the built module

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\ModuleSettings.Tests.ps1

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.uRADMonitor',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget
)

BeforeDiscovery {
    $PesterTestName     = (Get-Item -Path $PSCommandPath).Name
    $IsWindowsPlatform  = ($PSEdition -eq 'Desktop' -or $IsWindows)
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    Add-TestNetworkGuard -ModuleName $ModuleName

    $UserKey = 'secret-user-key-1234'

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    BeforeEach {
        $ConfigPath = Join-Path -Path $TestDrive -ChildPath 'Celerium.uRADMonitor'
        $ConfigFile = Join-Path -Path $ConfigPath -ChildPath 'config.psd1'

        Remove-Item -Path $ConfigPath -Recurse -Force -ErrorAction SilentlyContinue
        Remove-uRADMonitorAPIKey -WarningAction SilentlyContinue
        Add-uRADMonitorBaseURI -BaseURI 'https://data2.example.test/api/v1'
    }

    AfterEach {
        foreach ($Name in 'URADMONITOR_BASE_URI', 'URADMONITOR_USER_ID', 'URADMONITOR_USER_KEY', 'URADMONITOR_API_KEY') { [Environment]::SetEnvironmentVariable($Name, $null) }
    }

    Context "Export-uRADMonitorModuleSettings" {

        It "Throws when the user ID & user key are not set" {
            { Export-uRADMonitorModuleSettings -ConfigPath $ConfigPath -WarningAction SilentlyContinue } | Should -Throw '*uRADMonitorModuleApiSecretKey*'
            $ConfigFile | Should -Not -Exist
        }

        It "Exports the base URI, the user ID, & the encrypted user key" {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey

            Export-uRADMonitorModuleSettings -ConfigPath $ConfigPath -WarningAction SilentlyContinue

            $ConfigFile | Should -Exist
            $Config = Import-PowerShellDataFile -Path $ConfigFile
            $Config.uRADMonitorModuleBaseUri | Should -Be 'https://data2.example.test/api/v1'
            $Config.uRADMonitorModuleUserId | Should -Be '566'
            $Config.uRADMonitorModuleApiSecretKey | Should -Not -BeNullOrEmpty
        }

        It "Does not write the user key as plain text on Windows" -Skip:(-not $IsWindowsPlatform) {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey

            Export-uRADMonitorModuleSettings -ConfigPath $ConfigPath

            Get-Content -Path $ConfigFile -Raw | Should -Not -BeLike "*$UserKey*"
        }

        It "Uses the defined file name" {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey

            Export-uRADMonitorModuleSettings -ConfigPath $ConfigPath -ConfigFile 'MyConfig.psd1' -WarningAction SilentlyContinue

            Join-Path -Path $ConfigPath -ChildPath 'MyConfig.psd1' | Should -Exist
        }

    }

    Context "Import-uRADMonitorModuleSettings" {

        It "Restores the exported settings" {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey
            Export-uRADMonitorModuleSettings -ConfigPath $ConfigPath -WarningAction SilentlyContinue
            Remove-uRADMonitorAPIKey
            Remove-uRADMonitorBaseURI

            Import-uRADMonitorModuleSettings -ConfigPath $ConfigPath

            Get-uRADMonitorBaseURI | Should -Be 'https://data2.example.test/api/v1'
            Get-uRADMonitorAPIKey -UserId | Should -Be '566'
            Get-uRADMonitorAPIKey -AsPlainText | Should -Be $UserKey
        }

        It "Uses the main uRADMonitor server when nothing is configured" {
            Remove-uRADMonitorBaseURI

            Import-uRADMonitorModuleSettings -ConfigPath $ConfigPath

            Get-uRADMonitorBaseURI | Should -Be 'https://data.uradmonitor.com/api/v1'
            Get-uRADMonitorAPIKey -WarningAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Sets the user agent" {
            Import-uRADMonitorModuleSettings -ConfigPath $ConfigPath

            $uRADMonitorModuleUserAgent | Should -BeLike 'Celerium.uRADMonitor/*'
        }

        It "Prefers the environment variables over the configuration file" {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey
            Export-uRADMonitorModuleSettings -ConfigPath $ConfigPath -WarningAction SilentlyContinue
            Remove-uRADMonitorAPIKey

            $env:URADMONITOR_BASE_URI = 'https://data.env.test/api/v1'
            $env:URADMONITOR_USER_ID  = '42'
            $env:URADMONITOR_USER_KEY = 'env-key'

            Import-uRADMonitorModuleSettings -ConfigPath $ConfigPath

            Get-uRADMonitorBaseURI | Should -Be 'https://data.env.test/api/v1'
            Get-uRADMonitorAPIKey -UserId | Should -Be '42'
            Get-uRADMonitorAPIKey -AsPlainText | Should -Be 'env-key'
        }

        It "Accepts the older URADMONITOR_API_KEY environment variable" {
            $env:URADMONITOR_USER_ID  = '43'
            $env:URADMONITOR_API_KEY  = 'legacy-env-key'

            Import-uRADMonitorModuleSettings -ConfigPath $ConfigPath

            Get-uRADMonitorAPIKey -UserId | Should -Be '43'
            Get-uRADMonitorAPIKey -AsPlainText | Should -Be 'legacy-env-key'
        }

        It "Prefers URADMONITOR_USER_KEY over the older URADMONITOR_API_KEY" {
            $env:URADMONITOR_USER_ID  = '44'
            $env:URADMONITOR_USER_KEY = 'new-env-key'
            $env:URADMONITOR_API_KEY  = 'legacy-env-key'

            Import-uRADMonitorModuleSettings -ConfigPath $ConfigPath

            Get-uRADMonitorAPIKey -AsPlainText | Should -Be 'new-env-key'
        }

        It "Warns when the configuration file is not valid" {
            New-Item -Path $ConfigPath -ItemType Directory -Force | Out-Null
            Set-Content -Path $ConfigFile -Value 'this is not a data file'

            Import-uRADMonitorModuleSettings -ConfigPath $ConfigPath -WarningVariable Warning -WarningAction SilentlyContinue

            $Warning | Should -Not -BeNullOrEmpty
        }

    }

    Context "Get-uRADMonitorModuleSettings" {

        It "Returns the content of the configuration file" {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey
            Export-uRADMonitorModuleSettings -ConfigPath $ConfigPath -WarningAction SilentlyContinue

            $Settings = Get-uRADMonitorModuleSettings -ConfigPath $ConfigPath

            $Settings.uRADMonitorModuleUserId | Should -Be '566'
        }

        It "Returns nothing when there is no configuration file" {
            Get-uRADMonitorModuleSettings -ConfigPath $ConfigPath | Should -BeNullOrEmpty
        }

    }

    Context "Remove-uRADMonitorModuleSettings" {

        BeforeEach {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey
            Export-uRADMonitorModuleSettings -ConfigPath $ConfigPath -WarningAction SilentlyContinue
        }

        It "Removes the configuration folder" {
            Remove-uRADMonitorModuleSettings -ConfigPath $ConfigPath | Out-Null

            $ConfigPath | Should -Not -Exist
            Get-uRADMonitorAPIKey -UserId | Should -Be '566'
        }

        It "Does not remove anything with -WhatIf" {
            Remove-uRADMonitorModuleSettings -ConfigPath $ConfigPath -WhatIf

            $ConfigFile | Should -Exist
        }

        It "Does not remove the folder or call the variable removal functions with -WhatIf & -AndVariables" {
            $WhatIfPath = Join-Path -Path $TestDrive -ChildPath 'WhatIfSettings'
            New-Item -Path $WhatIfPath -ItemType Directory -Force > $null
            Mock Remove-uRADMonitorAPIKey -ModuleName $ModuleName { }
            Mock Remove-uRADMonitorBaseURI -ModuleName $ModuleName { }

            Remove-uRADMonitorModuleSettings -ConfigPath $WhatIfPath -AndVariables -WhatIf *> $null

            $WhatIfPath | Should -Exist
            Should -Invoke Remove-uRADMonitorAPIKey -ModuleName $ModuleName -Times 0 -Exactly
            Should -Invoke Remove-uRADMonitorBaseURI -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Removes the folder & calls the variable removal functions with -AndVariables" {
            $RemovePath = Join-Path -Path $TestDrive -ChildPath 'RemoveSettings'
            New-Item -Path $RemovePath -ItemType Directory -Force > $null
            Mock Remove-uRADMonitorAPIKey -ModuleName $ModuleName { }
            Mock Remove-uRADMonitorBaseURI -ModuleName $ModuleName { }

            Remove-uRADMonitorModuleSettings -ConfigPath $RemovePath -AndVariables | Out-Null

            $RemovePath | Should -Not -Exist
            Should -Invoke Remove-uRADMonitorAPIKey -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Remove-uRADMonitorBaseURI -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Also removes the variables with -AndVariables" {
            Remove-uRADMonitorModuleSettings -ConfigPath $ConfigPath -AndVariables | Out-Null

            $ConfigPath | Should -Not -Exist
            Get-Variable -Name 'uRADMonitorModuleApiSecretKey' -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            Get-Variable -Name 'uRADMonitorModuleBaseUri' -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Warns when the configuration folder does not exist" {
            Remove-uRADMonitorModuleSettings -ConfigPath $ConfigPath | Out-Null

            Remove-uRADMonitorModuleSettings -ConfigPath $ConfigPath -WarningVariable Warning -WarningAction SilentlyContinue

            $Warning | Should -Not -BeNullOrEmpty
        }

    }

}
