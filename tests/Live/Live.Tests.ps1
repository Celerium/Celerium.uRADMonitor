<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Live.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Live read-only Pester tests against the uRADMonitor API

.DESCRIPTION
    Makes real, read-only (GET) requests to the uRADMonitor API & optionally to a unit on the local network

    The tests are tagged 'Live' & are excluded by Invoke-PesterTests.ps1 unless -IncludeTag Live is used

    Every endpoint of the uRADMonitor API requires a user ID & user key, the "Unauthenticated" checks only
    verify that the API is reachable & that a call with credentials that are not valid fails (2 calls)

    The other tests are skipped unless the following environment variables are set:
        URADMONITOR_USER_ID     - Required, the uRADMonitor user ID
        URADMONITOR_USER_KEY    - Required, the uRADMonitor user key (URADMONITOR_API_KEY is also accepted)
        URADMONITOR_DEVICE_ID   - Required, the ID of a unit of the user to test against
        URADMONITOR_BASE_URI    - Optional, defaults to https://data.uradmonitor.com/api/v1
        URADMONITOR_LOCAL_IP    - Optional, the IP address of a unit on the local network, the local data
                                  test is skipped when it is not set (it does not use the cloud API)

    Every call counts towards the hourly & daily limits of the uRADMonitor Shield, the tests make at most
    10 calls to the API & wait 500 ms before each test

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
    .\build\Invoke-PesterTests.ps1 -Version 1.1.0 -IncludeTag Live -ExcludeTag Online

    Runs only the live tests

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
    $LiveUserKey        = if ($env:URADMONITOR_USER_KEY) { $env:URADMONITOR_USER_KEY } else { $env:URADMONITOR_API_KEY }
    $LiveConfigured     = [bool]($env:URADMONITOR_USER_ID -and $LiveUserKey -and $env:URADMONITOR_DEVICE_ID)
    $LocalConfigured    = [bool]$env:URADMONITOR_LOCAL_IP
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget -KeepEnvironment

    $DeviceId   = $env:URADMONITOR_DEVICE_ID
    $LocalIp    = $env:URADMONITOR_LOCAL_IP

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the live read-only functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('Live') {

    BeforeEach {
        # Spaces the calls to stay well below the uRADMonitor Shield limits
        Start-Sleep -Milliseconds 500
    }

    Context "Unauthenticated" {

        BeforeAll {
            # Credentials from the environment are kept aside & restored after the checks
            $SavedUserId    = Get-uRADMonitorAPIKey -UserId -WarningAction SilentlyContinue
            $SavedApiKey    = Get-uRADMonitorAPIKey -WarningAction SilentlyContinue
            $SavedBaseUri   = Get-uRADMonitorBaseURI -WarningAction SilentlyContinue

            Add-uRADMonitorBaseURI
            Add-uRADMonitorAPIKey -UserId 1 -ApiKey 'not-a-real-user-key'
        }

        AfterAll {
            Remove-uRADMonitorAPIKey -WarningAction SilentlyContinue
            if ($SavedUserId -and $SavedApiKey) { Add-uRADMonitorAPIKey -UserId $SavedUserId -ApiKeySecureString $SavedApiKey }
            if ($SavedBaseUri) { Add-uRADMonitorBaseURI -BaseURI $SavedBaseUri }
        }

        It "The API reports credentials that are not valid as unauthorized" {
            $Result = Test-uRADMonitorAPIKey

            $Result.StatusCode | Should -Be 401
            $Result.URI | Should -Be 'https://data.uradmonitor.com/api/v1/devices'
        }

        It "A function throws the error of the API for credentials that are not valid" {
            { Get-uRADMonitorDevice -WarningAction SilentlyContinue } | Should -Throw '*Invoke-uRADMonitorRequest*'
        }

    }

    Context "Authentication" -Skip:(-not $LiveConfigured) {

        It "The user ID & user key are valid" {
            (Test-uRADMonitorAPIKey).StatusCode | Should -Be 200
        }

        # Credentials that are not valid are covered by the Unauthenticated context

    }

    Context "Devices" -Skip:(-not $LiveConfigured) {

        It "Gets the units of the user" {
            $Devices = @(Get-uRADMonitorDevice)

            $Devices.Count | Should -BeGreaterThan 0
            $Devices.id | Should -Contain $DeviceId
        }

        It "Filters the unit by ID" {
            $Device = Get-uRADMonitorDevice -DeviceId $DeviceId

            @($Device).Count | Should -Be 1
            $Device.id | Should -Be $DeviceId
            $Device.TimeLastUtc | Should -BeOfType [datetime]
        }

        It "Gets the sensors of the unit" {
            $Sensors = @(Get-uRADMonitorDeviceSensor -DeviceId $DeviceId)

            $Sensors.Count | Should -BeGreaterThan 0
            $Sensors.Sensor | Should -Contain 'all'
            foreach ($Sensor in $Sensors) { $Sensor.Name | Should -Not -BeNullOrEmpty }
        }

        It "Throws for a unit that does not exist" {
            { Get-uRADMonitorDeviceSensor -DeviceId 'ZZZZZZZZ' -WarningAction SilentlyContinue } | Should -Throw '*Invalid id*'
        }

    }

    Context "Measurements" -Skip:(-not $LiveConfigured) {

        It "Gets the measurements of a single sensor of the last hour" {
            $Sensor = (Get-uRADMonitorDeviceSensor -DeviceId $DeviceId | Where-Object { $_.Sensor -notin 'all', 'timelocal' } | Select-Object -First 1).Sensor

            if (-not $Sensor) { Set-ItResult -Skipped -Because "the unit [ $DeviceId ] does not report a sensor to test"; return }

            $Data   = @(Get-uRADMonitorDeviceData -DeviceId $DeviceId -Sensor $Sensor -StartInterval 3600)

            if ($Data.Count -eq 0) { Set-ItResult -Skipped -Because "the unit has no [ $Sensor ] data in the last hour"; return }

            $Data[0].DeviceId | Should -Be $DeviceId
            $Data[0].PSObject.Properties.Name | Should -Contain $Sensor
            $Data[0].DateTimeUtc | Should -BeOfType [datetime]
        }

        It "Gets the measurements of every sensor between two dates" {
            { Get-uRADMonitorDeviceData -DeviceId $DeviceId -StartTime (Get-Date).AddHours(-2) -EndTime (Get-Date).AddHours(-1) } | Should -Not -Throw
        }

    }

    Context "Local data" -Skip:(-not $LocalConfigured) {

        It "Gets the local data of the unit" {
            $Data = Get-uRADMonitorLocalData -IPAddress $LocalIp -TimeoutSec 10

            $Data.IPAddress | Should -Be $LocalIp
            $Data.id | Should -Not -BeNullOrEmpty
        }

    }

}
