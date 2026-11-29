<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-LocalDataExample.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Reads the local data of one or more uRADMonitor units

.DESCRIPTION
    The Invoke-LocalDataExample.ps1 script reads the json data that a uRADMonitor unit serves from
    its own web server (http://<IPAddress>/j), for example:
        {"data":{"id":"110000A6","type":"1","detector":"SBM20","cpm":16,"temperature":8.50,"uptime":4240269}}

    The uRADMonitor API is not used, no user ID or user key is required

    The units can be read more than once with a pause in between

.PARAMETER IPAddress
    The IP address (or host name) of one or more units

.PARAMETER Count
    The number of times to read the units

    Default value: 1

.PARAMETER IntervalSeconds
    The number of seconds to wait between reads

    Default value: 10

.EXAMPLE
    .\Invoke-LocalDataExample.ps1 -IPAddress 172.22.10.50

    Reads the local data of the unit at 172.22.10.50 once

.EXAMPLE
    .\Invoke-LocalDataExample.ps1 -IPAddress 172.22.10.50, 172.22.10.51 -Count 6 -IntervalSeconds 30

    Reads two units 6 times, every 30 seconds

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

.LINK
    https://celerium.org

#>

#Requires -Version 5.1

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string[]]$IPAddress,

    [Parameter(Mandatory = $false)]
    [ValidateRange(1, 1000)]
    [int]$Count = 1,

    [Parameter(Mandatory = $false)]
    [ValidateRange(1, 3600)]
    [int]$IntervalSeconds = 10
)

if (-not (Get-Module -Name Celerium.uRADMonitor)) { Import-Module -Name Celerium.uRADMonitor -ErrorAction Stop }

for ($Read = 1; $Read -le $Count; $Read++) {

    Get-uRADMonitorLocalData -IPAddress $IPAddress | Select-Object -Property @{ Name = 'Time'; Expression = { Get-Date } }, *

    if ($Read -lt $Count) { Start-Sleep -Seconds $IntervalSeconds }

}
