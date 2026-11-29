<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-uRADMonitorRequest.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the Invoke-uRADMonitorRequest function

.DESCRIPTION
    Pester tests for the Invoke-uRADMonitorRequest function, no request is sent to uRADMonitor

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
    Invoke-Pester -Path .\Invoke-uRADMonitorRequest.Tests.ps1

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

    function New-FakeWebResponse {
        param ([string]$Content = '{"ok":true}')
        [PSCustomObject]@{
            StatusCode          = 200
            StatusDescription   = 'OK'
            RawContentStream    = [System.IO.MemoryStream]::new([System.Text.Encoding]::UTF8.GetBytes($Content))
            Headers             = @{ 'Content-Type' = 'application/json' }
        }
    }

    function New-FakeHttpError {
        param ([int]$StatusCode, [string]$Message = 'The remote server returned an error', [hashtable]$Headers = @{})
        $Exception = [FakeHttpException]::new($Message)
        $Exception.Response = [PSCustomObject]@{ StatusCode = $StatusCode; Headers = $Headers }
        return $Exception
    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ $BuildTarget ] version of [ $ModuleName ] with [ $PesterTestName ]" {

    Context "Invoke-uRADMonitorRequest API requests" {

        BeforeEach {
            Add-uRADMonitorBaseURI -BaseURI 'https://data.example.test/api/v1'
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey

            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse }
            Mock Start-Sleep -ModuleName $ModuleName {}
        }

        It "Sends a GET request with the authentication headers" {
            Invoke-uRADMonitorRequest -ResourceURI '/devices' | Out-Null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and
                $Uri -eq 'https://data.example.test/api/v1/devices' -and
                $Headers['X-User-id'] -eq '566' -and
                $Headers['X-User-hash'] -eq 'secret-user-key-1234' -and
                $Headers['Accept'] -eq 'application/json' -and
                $UserAgent -like 'Celerium.uRADMonitor/*'
            }
        }

        It "Adds the leading slash of the resource uri" {
            Invoke-uRADMonitorRequest -ResourceURI 'devices/110000A6' | Out-Null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Uri -eq 'https://data.example.test/api/v1/devices/110000A6' }
        }

        It "Returns the JSON response as an object" {
            (Invoke-uRADMonitorRequest -ResourceURI '/devices').ok | Should -BeTrue
        }

        It "Returns every item of a JSON array" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content '[{"id":"110000A6"},{"id":"110000AB"}]' }

            $Result = @(Invoke-uRADMonitorRequest -ResourceURI '/devices')
            $Result.Count | Should -Be 2
            $Result[1].id | Should -Be '110000AB'
        }

        It "Returns nothing for an empty JSON array" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content '[]' }

            @(Invoke-uRADMonitorRequest -ResourceURI '/devices/110000A6/all/60').Count | Should -Be 0
        }

        It "Returns the content that is not JSON as a string" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content 'plain text' }

            Invoke-uRADMonitorRequest -ResourceURI '/devices' | Should -Be 'plain text'
        }

        It "Decodes the response as UTF-8" {
            $Micro = [string][char]0xB5
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content ('{"unit":"' + $Micro + 'g/m3"}') }

            (Invoke-uRADMonitorRequest -ResourceURI '/devices').unit | Should -Be "${Micro}g/m3"
        }

        It "Sends a JSON body" {
            Invoke-uRADMonitorRequest -Method POST -ResourceURI '/devices' -Data @{ note = 'test' } | Out-Null

            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'POST' -and $Body -eq '{"note":"test"}' -and $ContentType -like 'application/json*'
            }
        }

        It "Keeps the user key out of the debug variable" {
            Invoke-uRADMonitorRequest -ResourceURI '/devices' | Out-Null

            $Debug = Get-Variable -Name 'Invoke_uRADMonitorRequest_Parameters' -Scope Global -ValueOnly
            $Debug.Headers['X-User-hash'] | Should -Be '*******'
            $Debug.Headers['X-User-id'] | Should -Be '566'
            $Debug.Uri | Should -Be 'https://data.example.test/api/v1/devices'
        }

        It "Throws when the base URI is not set" {
            Remove-uRADMonitorBaseURI

            { Invoke-uRADMonitorRequest -ResourceURI '/devices' } | Should -Throw '*Add-uRADMonitorBaseURI*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Throws when the user ID & user key are not set" {
            Remove-uRADMonitorAPIKey

            { Invoke-uRADMonitorRequest -ResourceURI '/devices' } | Should -Throw '*Add-uRADMonitorAPIKey*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Only accepts the supported methods" {
            { Invoke-uRADMonitorRequest -Method TRACE -ResourceURI '/devices' } | Should -Throw
        }

    }

    Context "Invoke-uRADMonitorRequest local requests" {

        BeforeEach {
            Remove-uRADMonitorAPIKey -WarningAction SilentlyContinue

            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content '{"data":{"id":"110000A6","cpm":16}}' }
            Mock Start-Sleep -ModuleName $ModuleName {}
        }

        It "Sends the request to the unit without credentials" {
            $Result = Invoke-uRADMonitorRequest -LocalUri 'http://172.22.10.50/j' -TimeoutSec 5

            $Result.data.cpm | Should -Be 16
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Uri -eq 'http://172.22.10.50/j' -and
                $TimeoutSec -eq 5 -and
                -not $Headers.ContainsKey('X-User-id') -and
                -not $Headers.ContainsKey('X-User-hash')
            }
        }

        It "Does not retry a unit that does not respond" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw [System.InvalidOperationException]::new('No route to host') }

            { Invoke-uRADMonitorRequest -LocalUri 'http://172.22.10.50/j' } | Should -Throw '*No route to host*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Only accepts an http or https uri" {
            { Invoke-uRADMonitorRequest -LocalUri 'ftp://172.22.10.50/j' } | Should -Throw
        }

    }

    Context "Invoke-uRADMonitorRequest error handling" {

        BeforeEach {
            Add-uRADMonitorBaseURI -BaseURI 'https://data.example.test/api/v1'
            Add-uRADMonitorAPIKey -UserId 566 -ApiKey $UserKey

            Mock Start-Sleep -ModuleName $ModuleName {}
        }

        It "Explains a [ 401 ] response" {
            $Exception = New-FakeHttpError -StatusCode 401
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw $Exception }

            { Invoke-uRADMonitorRequest -ResourceURI '/devices' -WarningAction SilentlyContinue } | Should -Throw '*401*Unauthorized*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Explains a [ 403 ] response" {
            $Exception = New-FakeHttpError -StatusCode 403
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw $Exception }

            { Invoke-uRADMonitorRequest -ResourceURI '/devices/110000A6' -WarningAction SilentlyContinue } | Should -Throw '*403*Access denied*/devices/110000A6*'
        }

        It "Throws the error that the API returns with a [ 200 ] response" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content '{"error":"Authentication failed"}' }

            { Invoke-uRADMonitorRequest -ResourceURI '/devices' } | Should -Throw '*Authentication failed*/devices*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Does not treat a response with more than an error property as an error" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { New-FakeWebResponse -Content '{"error":"x","id":"110000A6"}' }

            (Invoke-uRADMonitorRequest -ResourceURI '/devices').id | Should -Be '110000A6'
        }

        It "Explains a [ 429 ] response without retrying it" {
            $Exception = New-FakeHttpError -StatusCode 429 -Headers @{ 'Retry-After' = '60' }
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw $Exception }

            { Invoke-uRADMonitorRequest -ResourceURI '/devices' -WarningAction SilentlyContinue } | Should -Throw '*429*Shield*60*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Returns the message of any other error" {
            $Exception = New-FakeHttpError -StatusCode 404 -Message 'Not Found'
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw $Exception }

            { Invoke-uRADMonitorRequest -ResourceURI '/devices/FFFFFFFF' -WarningAction SilentlyContinue } | Should -Throw '*404*Not Found*'
        }

        It "Never returns the user key in an error" {
            $Exception = New-FakeHttpError -StatusCode 500 -Message 'Internal Server Error'
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw $Exception }

            $Message = try { Invoke-uRADMonitorRequest -ResourceURI '/devices' -WarningAction SilentlyContinue } catch { $_.Exception.Message }
            $Message | Should -Not -BeNullOrEmpty
            $Message | Should -Not -BeLike "*$UserKey*"
        }

        It "Retries a temporarily unavailable server" {
            $Exception = New-FakeHttpError -StatusCode 503
            $script:Calls = 0
            Mock Invoke-WebRequest -ModuleName $ModuleName {
                $script:Calls++
                if ($script:Calls -lt 3) { throw $Exception }
                New-FakeWebResponse
            }

            (Invoke-uRADMonitorRequest -ResourceURI '/devices' -WarningAction SilentlyContinue).ok | Should -BeTrue
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
            Should -Invoke Start-Sleep -ModuleName $ModuleName -Times 2 -Exactly
        }

        It "Stops after the maximum number of retries" {
            $Exception = New-FakeHttpError -StatusCode 503
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw $Exception }

            { Invoke-uRADMonitorRequest -ResourceURI '/devices' -WarningAction SilentlyContinue } | Should -Throw '*Maximum retry attempts*'
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 3 -Exactly
        }

        It "Never retries a write request" {
            $Exception = New-FakeHttpError -StatusCode 503
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw $Exception }

            { Invoke-uRADMonitorRequest -Method POST -ResourceURI '/devices' -WarningAction SilentlyContinue } | Should -Throw
            Should -Invoke Invoke-WebRequest -ModuleName $ModuleName -Times 1 -Exactly
        }

    }

}
