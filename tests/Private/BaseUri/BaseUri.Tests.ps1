<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: BaseUri.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the uRADMonitor base URI functions

.DESCRIPTION
    Pester tests for Add-uRADMonitorBaseURI, Get-uRADMonitorBaseURI, & Remove-uRADMonitorBaseURI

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
    Invoke-Pester -Path .\BaseUri.Tests.ps1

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

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Context "Add-uRADMonitorBaseURI" {

        It "Uses the main uRADMonitor server by default" {
            Add-uRADMonitorBaseURI

            Get-uRADMonitorBaseURI | Should -Be 'https://data.uradmonitor.com/api/v1'
        }

        It "Uses the main uRADMonitor server after the module is imported" {
            Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

            Get-uRADMonitorBaseURI | Should -Be 'https://data.uradmonitor.com/api/v1'
        }

        It "Removes the trailing slash" {
            Add-uRADMonitorBaseURI -BaseURI 'https://data2.uradmonitor.com/api/v1/'

            Get-uRADMonitorBaseURI | Should -Be 'https://data2.uradmonitor.com/api/v1'
        }

        It "Accepts the base URI from the pipeline" {
            'https://data2.uradmonitor.com/api/v1' | Add-uRADMonitorBaseURI

            Get-uRADMonitorBaseURI | Should -Be 'https://data2.uradmonitor.com/api/v1'
        }

        It "Does not accept [ <Uri> ]" -ForEach @(
            @{ Uri = 'http://data.uradmonitor.com/api/v1' }
            @{ Uri = 'data.uradmonitor.com/api/v1' }
            @{ Uri = 'ftp://data.uradmonitor.com/api/v1' }
        ) {
            { Add-uRADMonitorBaseURI -BaseURI $Uri } | Should -Throw '*not valid*'
        }

        It "Uses the standard [ BaseURI ] parameter name" {
            @((Get-Command -Name Add-uRADMonitorBaseURI).Parameters.Keys) -ccontains 'BaseURI' | Should -BeTrue
            @((Get-Command -Name Test-uRADMonitorAPIKey).Parameters.Keys) -ccontains 'BaseURI' | Should -BeTrue
        }

        It "Has the [ Set ] aliases" {
            (Get-Alias -Name 'Set-uRADMonitorBaseURI').ResolvedCommand.Name | Should -Be 'Add-uRADMonitorBaseURI'
        }

    }

    Context "Remove-uRADMonitorBaseURI" {

        It "Removes the base URI" {
            Add-uRADMonitorBaseURI

            Remove-uRADMonitorBaseURI

            Get-Variable -Name 'uRADMonitorModuleBaseUri' -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Warns when the base URI is not set" {
            Remove-uRADMonitorBaseURI -WarningAction SilentlyContinue

            Get-uRADMonitorBaseURI -WarningVariable Warning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $Warning | Should -Not -BeNullOrEmpty
        }

    }

}
