---
document type: module
Help Version: 1.0.0.0
HelpInfoUri: 
Locale: en-US
Module Guid: c123bf86-7d85-4749-b97c-cff59e805857
Module Name: Celerium.uRADMonitor
PlatyPS schema version: 2024-05-01
title: Celerium.uRADMonitor Module
parent: Home
---

# Celerium.uRADMonitor Module

## Description

This module provides a PowerShell wrapper for the uRADMonitor REST API (v1) and for the local json data of uRADMonitor units. The uRADMonitor API is read-only (GET). Supports Windows PowerShell 5.1 and PowerShell 7+ on Windows, Linux, & macOS

## Celerium.uRADMonitor

### [Add-uRADMonitorAPIKey](site/Internal/Add-uRADMonitorAPIKey.md)

Sets your user ID & user key used to authenticate API calls

### [Add-uRADMonitorBaseURI](site/Internal/Add-uRADMonitorBaseURI.md)

Sets the base URI for the uRADMonitor API connection

### [Export-uRADMonitorModuleSettings](site/Internal/Export-uRADMonitorModuleSettings.md)

Exports the uRADMonitor BaseURI & API configuration information to file

### [Get-uRADMonitorAPIKey](site/Internal/Get-uRADMonitorAPIKey.md)

Gets the uRADMonitor user key or user ID

### [Get-uRADMonitorBaseURI](site/Internal/Get-uRADMonitorBaseURI.md)

Shows the uRADMonitor base URI

### [Get-uRADMonitorDevice](site/Devices/Get-uRADMonitorDevice.md)

Gets the uRADMonitor units of the user

### [Get-uRADMonitorDeviceData](site/Measurements/Get-uRADMonitorDeviceData.md)

Gets the measurements of a uRADMonitor unit

### [Get-uRADMonitorDeviceSensor](site/Devices/Get-uRADMonitorDeviceSensor.md)

Gets the sensors of a uRADMonitor unit

### [Get-uRADMonitorLocalData](site/Local/Get-uRADMonitorLocalData.md)

Gets the local data of a uRADMonitor unit

### [Get-uRADMonitorModuleSettings](site/Internal/Get-uRADMonitorModuleSettings.md)

Gets the saved uRADMonitor configuration settings

### [Import-uRADMonitorModuleSettings](site/Internal/Import-uRADMonitorModuleSettings.md)

Imports the uRADMonitor BaseURI & API configuration information to the current session

### [Invoke-uRADMonitorRequest](site/Internal/Invoke-uRADMonitorRequest.md)

Makes an API request to uRADMonitor

### [Remove-uRADMonitorAPIKey](site/Internal/Remove-uRADMonitorAPIKey.md)

Removes the user ID & user key from the global variables

### [Remove-uRADMonitorBaseURI](site/Internal/Remove-uRADMonitorBaseURI.md)

Removes the uRADMonitor base URI global variable

### [Remove-uRADMonitorModuleSettings](site/Internal/Remove-uRADMonitorModuleSettings.md)

Removes the stored uRADMonitor configuration folder

### [Test-uRADMonitorAPIKey](site/Internal/Test-uRADMonitorAPIKey.md)

Test the uRADMonitor user ID & user key
