<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: ApiKeys.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the uRADMonitor user ID & user key functions

.DESCRIPTION
    Pester tests for Add-uRADMonitorAPIKey, Get-uRADMonitorAPIKey, Remove-uRADMonitorAPIKey,
    & Test-uRADMonitorAPIKey, no request is sent to uRADMonitor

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
    Invoke-Pester -Path .\ApiKeys.Tests.ps1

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
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    Add-TestNetworkGuard -ModuleName $ModuleName
    Add-FakeHttpException

    $UserKey = 'secret-user-key-1234'

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Context "Add-uRADMonitorAPIKey" {

        BeforeEach {
            Remove-Variable -Name 'uRADMonitorModuleApiSecretKey', 'uRADMonitorModuleUserId' -Scope Global -Force -ErrorAction SilentlyContinue
        }

        It "Stores the user ID & the user key as a SecureString" {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey

            $uRADMonitorModuleUserId | Should -Be '566'
            $uRADMonitorModuleApiSecretKey | Should -BeOfType [securestring]
            Get-uRADMonitorAPIKey -AsPlainText | Should -Be $UserKey
        }

        It "Accepts the user key from the pipeline" {
            $UserKey | Add-uRADMonitorAPIKey -UserId 566

            Get-uRADMonitorAPIKey -AsPlainText | Should -Be $UserKey
        }

        It "Accepts a SecureString" {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKeySecureString (ConvertTo-SecureString $UserKey -AsPlainText -Force)

            Get-uRADMonitorAPIKey -AsPlainText | Should -Be $UserKey
        }

        It "Replaces a stored user ID & user key" {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey
            Add-uRADMonitorAPIKey -UserId 12 -ApiKey 'other'

            Get-uRADMonitorAPIKey -UserId | Should -Be '12'
            Get-uRADMonitorAPIKey -AsPlainText | Should -Be 'other'
        }

        It "Only accepts a numeric user ID" {
            { Add-uRADMonitorAPIKey -UserId 'abc' -ApiKey $UserKey } | Should -Throw
        }

        It "Has the [ Set ] aliases" {
            (Get-Alias -Name 'Set-uRADMonitorAPIKey').ResolvedCommand.Name | Should -Be 'Add-uRADMonitorAPIKey'
        }

    }

    Context "Get-uRADMonitorAPIKey" {

        It "Returns the user key as a SecureString by default" {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey

            Get-uRADMonitorAPIKey | Should -BeOfType [securestring]
        }

        It "Returns the user ID" {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey

            Get-uRADMonitorAPIKey -UserId | Should -Be '566'
        }

        It "Warns when the user key is not set" {
            Remove-uRADMonitorAPIKey

            Get-uRADMonitorAPIKey -WarningVariable Warning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $Warning | Should -Not -BeNullOrEmpty
        }

    }

    Context "Remove-uRADMonitorAPIKey" {

        It "Removes the user ID & the user key" {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey

            Remove-uRADMonitorAPIKey

            Get-Variable -Name 'uRADMonitorModuleApiSecretKey' -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            Get-Variable -Name 'uRADMonitorModuleUserId' -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Does not remove anything with -WhatIf" {
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey

            Remove-uRADMonitorAPIKey -WhatIf

            Get-uRADMonitorAPIKey -UserId | Should -Be '566'
        }

        It "Warns when there is nothing to remove" {
            Remove-uRADMonitorAPIKey -WarningAction SilentlyContinue
            Remove-uRADMonitorAPIKey -WarningVariable Warning -WarningAction SilentlyContinue

            $Warning | Should -Not -BeNullOrEmpty
        }

    }

    Context "Test-uRADMonitorAPIKey" {

        BeforeEach {
            Add-uRADMonitorBaseURI -BaseURI 'https://data.example.test/api/v1'
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey
        }

        It "Tests the /devices endpoint with the authentication headers" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { [PSCustomObject]@{ StatusCode = 200; StatusDescription = 'OK' } }

            $Result = Test-uRADMonitorAPIKey

            $Result.StatusCode | Should -Be 200
            $Result.URI | Should -Be 'https://data.example.test/api/v1/devices'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and $Headers['X-User-id'] -eq '566' -and $Headers['X-User-hash'] -eq 'secret-user-key-1234'
            }
        }

        It "Uses the defined base URI" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { [PSCustomObject]@{ StatusCode = 200; StatusDescription = 'OK' } }

            (Test-uRADMonitorAPIKey -BaseURI 'https://data2.example.test/api/v1/').URI | Should -Be 'https://data2.example.test/api/v1/devices'
        }

        It "Returns a [ 401 ] status code when the API reports that the authentication failed" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { [PSCustomObject]@{ StatusCode = 200; StatusDescription = 'OK'; Content = '{"error":"Authentication failed"}' } }

            $Result = Test-uRADMonitorAPIKey

            $Result.StatusCode | Should -Be 401
            $Result.StatusDescription | Should -Be 'Unauthorized'
            $Result.Message | Should -Be 'Authentication failed'
        }

        It "Returns the status code of a failed request without the user key" {
            $Exception = [FakeHttpException]::new("Unauthorized $UserKey")
            $Exception.Response = [PSCustomObject]@{ StatusCode = 401; StatusDescription = 'Unauthorized'; ReasonPhrase = 'Unauthorized' }
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw $Exception }

            $Result = Test-uRADMonitorAPIKey

            $Result.StatusCode | Should -Be 401
            $Result.Message | Should -Not -BeLike "*$UserKey*"
        }

        It "Writes an error when the user ID & user key are not set" {
            Remove-uRADMonitorAPIKey
            Mock Invoke-WebRequest -ModuleName $ModuleName {}

            Test-uRADMonitorAPIKey -ErrorVariable TestError -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            $TestError | Should -Not -BeNullOrEmpty
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

}
