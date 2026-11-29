<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: PublicFunctions.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the public functions of the uRADMonitor module

.DESCRIPTION
    Pester tests for the public functions of the uRADMonitor module, the requests that are made by
    Invoke-uRADMonitorRequest are mocked so that nothing is sent to uRADMonitor or to a unit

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
    Invoke-Pester -Path .\PublicFunctions.Tests.ps1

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

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    # Pester only exposes the keys of hashtables as variables in -ForEach tests
    $EndpointRows = @((Get-TestEndpointData).Rows | ForEach-Object { @{ Category = $_.Category; EndpointUri = $_.EndpointUri; Method = $_.Method; Function = $_.Function; Example = $_.Example } })

}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget
    Add-TestNetworkGuard -ModuleName $ModuleName

    $RootPath = Get-TestRootPath

    $FakeDevices = @(
        [PSCustomObject]@{ id = '110000A6'; timefirst = 1726587803; timelast = 1740313993; city = 'Black Hawk'; status = 1; last_temperature = '1.50' }
        [PSCustomObject]@{ id = '110000AB'; timefirst = 1726587900; timelast = 1740314000; city = 'Rapid City'; status = $null; last_temperature = '3.00' }
        [PSCustomObject]@{ id = '82000466'; timefirst = 1726588000; timelast = 1740314100; city = 'Fyrunga'; status = 1; last_temperature = '7.81' }
    )

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Context "Network guard" {

        It "Unmocked HTTP requests throw instead of reaching the network" {
            InModuleScope -ModuleName $ModuleName {
                { Invoke-WebRequest -Uri 'https://data.example.test/api/v1/devices' -UseBasicParsing } | Should -Throw '*Unmocked Invoke-WebRequest*'
                { Invoke-RestMethod -Uri 'https://data.example.test/api/v1/devices' } | Should -Throw '*Unmocked Invoke-RestMethod*'
            }
        }

    }

    Context "Get-uRADMonitorDevice" {

        BeforeEach {
            Mock Invoke-uRADMonitorRequest -ModuleName $ModuleName { $FakeDevices | ForEach-Object { $_.PSObject.Copy() } }
        }

        It "Gets the units from the /devices endpoint" {
            $Devices = @(Get-uRADMonitorDevice)

            $Devices.Count | Should -Be 3
            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'GET' -and $ResourceURI -eq '/devices' }
        }

        It "Converts the unix timestamps to UTC dates" {
            $Device = Get-uRADMonitorDevice -DeviceId 110000A6

            $Device.TimeFirstUtc | Should -Be ([datetime]::new(2024, 9, 17, 15, 43, 23, [System.DateTimeKind]::Utc))
            $Device.TimeLastUtc.Kind | Should -Be 'Utc'
            $Device.timelast | Should -Be 1740313993
        }

        It "Returns the response as is with -Raw" {
            $Device = @(Get-uRADMonitorDevice -Raw)[0]

            $Device.id | Should -Be '110000A6'
            $Device.PSObject.Properties.Name | Should -Not -Contain 'TimeFirstUtc'
        }

        It "Filters by the unit ID" {
            @(Get-uRADMonitorDevice -DeviceId 110000AB).id | Should -Be '110000AB'
        }

        It "Filters by multiple unit IDs & wildcards" {
            @(Get-uRADMonitorDevice -DeviceId '1100*', '8200*').Count | Should -Be 3
            @(Get-uRADMonitorDevice -DeviceId '1100*').Count | Should -Be 2
        }

        It "Returns nothing when no unit matches" {
            @(Get-uRADMonitorDevice -DeviceId 'FFFFFFFF').Count | Should -Be 0
        }

        It "Returns nothing when the user has no units" {
            Mock Invoke-uRADMonitorRequest -ModuleName $ModuleName {}

            @(Get-uRADMonitorDevice).Count | Should -Be 0
        }

        It "Has the [ URM ] alias" {
            (Get-Alias -Name 'Get-URMDevice').ResolvedCommand.Name | Should -Be 'Get-uRADMonitorDevice'
        }

    }

    Context "Get-uRADMonitorDeviceSensor" {

        BeforeEach {
            Mock Invoke-uRADMonitorRequest -ModuleName $ModuleName {
                '{"timelocal":["Timelocal","s"],"temperature":["Temperature","C"],"all":["All",""]}' | ConvertFrom-Json
            }
        }

        It "Gets the sensors from the /devices/{id} endpoint" {
            $Sensors = @(Get-uRADMonitorDeviceSensor -DeviceId 110000A6)

            $Sensors.Count | Should -Be 3
            $Sensors[1].DeviceId | Should -Be '110000A6'
            $Sensors[1].Sensor | Should -Be 'temperature'
            $Sensors[1].Name | Should -Be 'Temperature'
            $Sensors[1].Unit | Should -Be 'C'
            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'GET' -and $ResourceURI -eq '/devices/110000A6' }
        }

        It "Returns the response as is with -Raw" {
            $Response = Get-uRADMonitorDeviceSensor -DeviceId 110000A6 -Raw

            $Response.temperature[0] | Should -Be 'Temperature'
        }

        It "Gets the sensors of every unit from the pipeline" {
            $Sensors = @($FakeDevices | Get-uRADMonitorDeviceSensor)

            $Sensors.Count | Should -Be 9
            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/devices/82000466' }
        }

        It "Accepts the unit ID from the pipeline" {
            '110000A6' | Get-uRADMonitorDeviceSensor | Out-Null

            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/devices/110000A6' }
        }

        It "Does not accept the unit ID [ <DeviceId> ]" -ForEach @(
            @{ DeviceId = '../devices' }
            @{ DeviceId = '1100 00A6' }
            @{ DeviceId = '' }
        ) {
            { Get-uRADMonitorDeviceSensor -DeviceId $DeviceId } | Should -Throw
            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context "Get-uRADMonitorDeviceData" {

        BeforeEach {
            Mock Invoke-uRADMonitorRequest -ModuleName $ModuleName {
                # Windows PowerShell does not enumerate the array on its own
                $Measurements = '[{"time":"1500498412","temperature":"22.00"},{"time":"1500498472","temperature":"21.93"}]' | ConvertFrom-Json
                $Measurements
            }
        }

        It "Gets the measurements of the last number of seconds" {
            $Data = @(Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor temperature -StartInterval 120)

            $Data.Count | Should -Be 2
            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'GET' -and $ResourceURI -eq '/devices/110000A6/temperature/120' }
        }

        It "Uses every sensor by default" {
            Get-uRADMonitorDeviceData -DeviceId 110000A6 -StartInterval 3600 | Out-Null

            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/devices/110000A6/all/3600' }
        }

        It "Gets the measurements between two moments" {
            Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor cpm -StartInterval 7200 -StopInterval 3600 | Out-Null

            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/devices/110000A6/cpm/7200/3600' }
        }

        It "Converts the dates to the number of seconds from now" {
            $Start  = [datetime]::UtcNow.AddHours(-2)
            $End    = [datetime]::UtcNow.AddHours(-1)

            Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor cpm -StartTime $Start -EndTime $End | Out-Null

            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -match '^/devices/110000A6/cpm/(?<Start>\d+)/(?<Stop>\d+)$' -and
                [Math]::Abs([int]$Matches.Start - 7200) -le 30 -and
                [Math]::Abs([int]$Matches.Stop - 3600) -le 30
            }
        }

        It "Uses the current moment when there is no end date" {
            Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor cpm -StartTime ([datetime]::UtcNow.AddMinutes(-10)) | Out-Null

            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $ResourceURI -match '^/devices/110000A6/cpm/(?<Start>\d+)$' -and [Math]::Abs([int]$Matches.Start - 600) -le 30
            }
        }

        It "Adds the unit ID & the UTC date to every measurement" {
            $Data = @(Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor temperature -StartInterval 120)

            $Data[0].DeviceId | Should -Be '110000A6'
            $Data[0].DateTimeUtc | Should -Be ([datetime]::new(2017, 7, 19, 21, 6, 52, [System.DateTimeKind]::Utc))
            $Data[0].temperature | Should -Be '22.00'
        }

        It "Returns the response as is with -Raw" {
            $Data = @(Get-uRADMonitorDeviceData -DeviceId 110000A6 -StartInterval 120 -Raw)

            $Data.Count | Should -Be 2
            $Data[0].PSObject.Properties.Name | Should -Not -Contain 'DateTimeUtc'
        }

        It "Returns nothing when the unit has no data" {
            Mock Invoke-uRADMonitorRequest -ModuleName $ModuleName {}

            @(Get-uRADMonitorDeviceData -DeviceId 110000A6 -StartInterval 120).Count | Should -Be 0
        }

        It "Gets the measurements of every unit from the pipeline" {
            $Data = @($FakeDevices | Get-uRADMonitorDeviceData -Sensor temperature -StartInterval 60)

            $Data.Count | Should -Be 6
            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $ResourceURI -eq '/devices/110000AB/temperature/60' }
        }

        It "Throws when the start is not before the end" {
            { Get-uRADMonitorDeviceData -DeviceId 110000A6 -StartInterval 60 -StopInterval 60 } | Should -Throw '*must be before*'
            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Warns when the period is longer than 24 hours for every sensor" {
            Get-uRADMonitorDeviceData -DeviceId 110000A6 -StartInterval 90000 -WarningVariable Warning -WarningAction SilentlyContinue | Out-Null

            $Warning | Should -Not -BeNullOrEmpty
        }

        It "Does not warn when the period is longer than 24 hours for a single sensor" {
            Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor cpm -StartInterval 90000 -WarningVariable Warning -WarningAction SilentlyContinue | Out-Null

            $Warning | Should -BeNullOrEmpty
        }

        It "Does not accept the sensor [ <Sensor> ]" -ForEach @(
            @{ Sensor = 'a/b' }
            @{ Sensor = '../all' }
            @{ Sensor = 'temp erature' }
        ) {
            { Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor $Sensor -StartInterval 60 } | Should -Throw
            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Does not accept an interval that is not positive" {
            { Get-uRADMonitorDeviceData -DeviceId 110000A6 -StartInterval 0 } | Should -Throw
        }

    }

    Context "Get-uRADMonitorLocalData" {

        BeforeEach {
            Mock Invoke-uRADMonitorRequest -ModuleName $ModuleName {
                '{"data":{ "id":"110000A6","type":"1","detector":"SBM20","cpm":16,"temperature":8.50,"uptime": 4240269}}' | ConvertFrom-Json
            }
        }

        It "Gets the local data of a unit" {
            $Data = Get-uRADMonitorLocalData -IPAddress 172.22.10.50

            $Data.IPAddress | Should -Be '172.22.10.50'
            $Data.id | Should -Be '110000A6'
            $Data.type | Should -Be '1'
            $Data.detector | Should -Be 'SBM20'
            $Data.cpm | Should -Be 16
            $Data.temperature | Should -Be 8.5
            $Data.uptime | Should -Be 4240269
            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Method -eq 'GET' -and $LocalUri -eq 'http://172.22.10.50/j' -and $TimeoutSec -eq 10 }
        }

        It "Does not use the API credentials" {
            Remove-uRADMonitorAPIKey -WarningAction SilentlyContinue

            { Get-uRADMonitorLocalData -IPAddress 172.22.10.50 } | Should -Not -Throw
            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { -not $ResourceURI }
        }

        It "Uses the defined timeout" {
            Get-uRADMonitorLocalData -IPAddress 172.22.10.50 -TimeoutSec 3 | Out-Null

            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $TimeoutSec -eq 3 }
        }

        It "Gets the local data of multiple units from the pipeline" {
            $Data = @('172.22.10.50', '172.22.10.51' | Get-uRADMonitorLocalData)

            $Data.Count | Should -Be 2
            $Data[1].IPAddress | Should -Be '172.22.10.51'
            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $LocalUri -eq 'http://172.22.10.51/j' }
        }

        It "Gets the local data with a host name" {
            Get-uRADMonitorLocalData -IPAddress 'unit-garage.local' | Out-Null

            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $LocalUri -eq 'http://unit-garage.local/j' }
        }

        It "Wraps an IPv6 address in brackets" {
            Get-uRADMonitorLocalData -IPAddress 'fd00::1234' | Out-Null

            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $LocalUri -eq 'http://[fd00::1234]/j' }
        }

        It "Returns the response of the unit as is with -Raw" {
            $Response = Get-uRADMonitorLocalData -IPAddress 172.22.10.50 -Raw

            $Response.data.cpm | Should -Be 16
            $Response.PSObject.Properties.Name | Should -Not -Contain 'IPAddress'
        }

        It "Writes an error for a unit that does not respond & continues with the next unit" {
            Mock Invoke-uRADMonitorRequest -ModuleName $ModuleName { throw 'No route to host' } -ParameterFilter { $LocalUri -like '*172.22.10.50*' }
            Mock Invoke-uRADMonitorRequest -ModuleName $ModuleName { '{"data":{"id":"110000AB"}}' | ConvertFrom-Json } -ParameterFilter { $LocalUri -like '*172.22.10.51*' }

            $Data = @('172.22.10.50', '172.22.10.51' | Get-uRADMonitorLocalData -ErrorVariable LocalError -ErrorAction SilentlyContinue)

            $Data.Count | Should -Be 1
            $Data[0].id | Should -Be '110000AB'
            "$LocalError" | Should -BeLike '*172.22.10.50*No route to host*'
        }

        It "Writes an error when the response is not local uRADMonitor data" {
            Mock Invoke-uRADMonitorRequest -ModuleName $ModuleName { '<html></html>' }

            $Data = @(Get-uRADMonitorLocalData -IPAddress 172.22.10.50 -ErrorVariable LocalError -ErrorAction SilentlyContinue)

            $Data.Count | Should -Be 0
            "$LocalError" | Should -BeLike '*not valid uRADMonitor local data*'
        }

        It "Does not accept the address [ <IPAddress> ]" -ForEach @(
            @{ IPAddress = '172.22.10.50/j' }
            @{ IPAddress = 'http://172.22.10.50' }
            @{ IPAddress = '172.22.10.50 evil' }
        ) {
            { Get-uRADMonitorLocalData -IPAddress $IPAddress } | Should -Throw
            Should -Invoke Invoke-uRADMonitorRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Has the [ URM ] alias" {
            (Get-Alias -Name 'Get-URMLocalData').ResolvedCommand.Name | Should -Be 'Get-uRADMonitorLocalData'
        }

    }

    Context "Endpoint tracking" {

        It "[ <Function> ] of [ <EndpointUri> ] exists in the module" -ForEach $EndpointRows {
            (Get-Module -Name $ModuleName).ExportedFunctions.Keys | Should -Contain $Function
        }

        It "The example [ <Example> ] of [ <Function> ] exists" -ForEach ($EndpointRows | Where-Object { $_.Example -and $_.Example -ne 'N/A' }) {
            Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'examples') -ChildPath "$Example.ps1" | Should -Exist
        }

        It "Every public function is tracked in the endpoints.csv file" {
            $Tracked = @((Get-TestEndpointData).Rows.Function)
            $PublicFunctions = Get-ChildItem -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath $ModuleName) -ChildPath 'Public') -Filter '*.ps1' -Recurse | ForEach-Object { $_.BaseName }

            foreach ($Function in $PublicFunctions) { $Tracked | Should -Contain $Function }
        }

        It "Every public function only uses the Get verb because the uRADMonitor API is read-only" {
            $PublicFunctions = Get-ChildItem -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath $ModuleName) -ChildPath 'Public') -Filter '*.ps1' -Recurse | ForEach-Object { $_.BaseName }

            foreach ($Function in $PublicFunctions) { $Function | Should -BeLike 'Get-uRADMonitor*' }
        }

    }

}
