<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Invoke-DeviceDataExportExample.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Returns (and optionally exports to CSV) the measurements of a uRADMonitor unit

.DESCRIPTION
    The Invoke-DeviceDataExportExample.ps1 script gets the measurements of one sensor
    (or every sensor) of a uRADMonitor unit for the last number of hours

    uRADMonitor returns up to 2 months of data for a single sensor & up to 24 hours of data
    for every sensor ("all"). Every call counts towards the uRADMonitor Shield limits

    Only read-only (GET) requests are used

.PARAMETER DeviceId
    The ID of the uRADMonitor unit, such as 110000A6

.PARAMETER Sensor
    The sensor to get the measurements of, such as temperature or cpm

    Default value: all

.PARAMETER Hours
    The number of hours of data to get

    Default value: 24

.PARAMETER Path
    The path of the CSV file to export the measurements to

    When not defined the measurements are only returned

.EXAMPLE
    .\Invoke-DeviceDataExportExample.ps1 -DeviceId 110000A6 -Sensor cpm -Hours 6

    Returns the radiation measurements (cpm) of the last 6 hours

.EXAMPLE
    .\Invoke-DeviceDataExportExample.ps1 -DeviceId 110000A6 -Path .\110000A6.csv

    Exports every measurement of the last 24 hours to a CSV file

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
    [string]$DeviceId,

    [Parameter(Mandatory = $false)]
    [string]$Sensor = 'all',

    [Parameter(Mandatory = $false)]
    [ValidateRange(1, 1440)]
    [int]$Hours = 24,

    [Parameter(Mandatory = $false)]
    [string]$Path
)

if (-not (Get-Module -Name Celerium.uRADMonitor)) { Import-Module -Name Celerium.uRADMonitor -ErrorAction Stop }

$Measurements = @(Get-uRADMonitorDeviceData -DeviceId $DeviceId -Sensor $Sensor -StartInterval ($Hours * 3600))

Write-Output "Found [ $($Measurements.Count) ] measurements of [ $DeviceId ] in the last [ $Hours ] hours"

if ($Path -and $Measurements.Count -gt 0) {
    $Measurements | Export-Csv -Path $Path -NoTypeInformation -Encoding UTF8
    Write-Output "Exported the measurements to [ $Path ]"
}

$Measurements
