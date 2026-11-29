<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-DeviceOverviewExample.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Shows an overview of the uRADMonitor units of a user

.DESCRIPTION
    The Invoke-DeviceOverviewExample.ps1 script shows the status, location, & the last
    value of every sensor of the uRADMonitor units of a user

    Only a single call to the /devices endpoint is needed to get the last values, which is the
    uRADMonitor recommended way of getting data. The sensors of every unit are only requested
    with -IncludeSensors because every call counts towards the uRADMonitor Shield limits

    Only read-only (GET) requests are used

.PARAMETER UserId
    The uRADMonitor user ID

    By default the user ID that is stored with Add-uRADMonitorAPIKey or
    the URADMONITOR_USER_ID environment variable is used

.PARAMETER ApiKey
    The uRADMonitor user key

    By default the user key that is stored with Add-uRADMonitorAPIKey or
    the URADMONITOR_USER_KEY environment variable is used

.PARAMETER DeviceId
    Only shows the units with these IDs, wildcards are supported

.PARAMETER OnlineOnly
    Only shows the units that are online

.PARAMETER IncludeSensors
    Also gets the sensors of every unit

.EXAMPLE
    .\Invoke-DeviceOverviewExample.ps1

    Shows an overview of every unit of the stored user

.EXAMPLE
    .\Invoke-DeviceOverviewExample.ps1 -DeviceId 110000A6 -IncludeSensors

    Shows the unit with the ID 110000A6 & its sensors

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
    [Parameter(Mandatory = $false)]
    [ValidatePattern('^\d+$')]
    [string]$UserId,

    [Parameter(Mandatory = $false)]
    [string]$ApiKey,

    [Parameter(Mandatory = $false)]
    [string[]]$DeviceId,

    [Parameter(Mandatory = $false)]
    [switch]$OnlineOnly,

    [Parameter(Mandatory = $false)]
    [switch]$IncludeSensors
)

if (-not (Get-Module -Name Celerium.uRADMonitor)) { Import-Module -Name Celerium.uRADMonitor -ErrorAction Stop }

if ($UserId -and $ApiKey) { Add-uRADMonitorAPIKey -UserId $UserId -ApiKey $ApiKey }

$DeviceParameters = @{}
if ($DeviceId) { $DeviceParameters.DeviceId = $DeviceId }

$Devices = @(Get-uRADMonitorDevice @DeviceParameters)
if ($OnlineOnly) { $Devices = @($Devices | Where-Object { $_.status -eq 1 }) }

Write-Output "Found [ $($Devices.Count) ] uRADMonitor units"

$Overview = foreach ($Device in $Devices) {

    $LastValues = foreach ($Property in $Device.PSObject.Properties | Where-Object { $_.Name -like 'last_*' }) {
        "$($Property.Name -replace '^last_', '')=$($Property.Value)"
    }

    [PSCustomObject]@{
        Id          = $Device.id
        Online      = $Device.status -eq 1
        City        = $Device.city
        Country     = $Device.country
        Detector    = $Device.detector
        LastSeenUtc = $Device.TimeLastUtc
        LastValues  = $LastValues -join '; '
    }

}

$Overview | Format-Table -AutoSize

if ($IncludeSensors) {
    $Devices | Get-uRADMonitorDeviceSensor | Format-Table -AutoSize
}
