---
document type: cmdlet
external help file: Celerium.uRADMonitor-Help.xml
grand_parent: Devices
HelpUri: https://celerium.github.io/Celerium.uRADMonitor/site/Devices/Get-uRADMonitorDevice.html
Locale: en-US
Module Name: Celerium.uRADMonitor
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-uRADMonitorDevice
---

# Get-uRADMonitorDevice

## SYNOPSIS

Gets the uRADMonitor units of the user

## SYNTAX

### __AllParameterSets

```
Get-uRADMonitorDevice [[-DeviceId] <string[]>] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-URMDevice

## DESCRIPTION

The Get-uRADMonitorDevice cmdlet invokes the GET method of the /devices endpoint (devices)

Returns the summary of every uRADMonitor unit the user is either the owner of or has
global access to, including the location, the status, & the last (last_XX) and average (avg_XX)
value of every sensor

Fetching only this list & using the last_XX values is the recommended method to get data
as it uses the least amount of uRADMonitor server resources

The unix timestamps timefirst & timelast are also returned as the UTC dates
TimeFirstUtc & TimeLastUtc, use -Raw to return the response as is

## EXAMPLES

### EXAMPLE 1

```powershell
Get-uRADMonitorDevice
```

Returns every uRADMonitor unit of the user

### EXAMPLE 2

```powershell
Get-uRADMonitorDevice -DeviceId 110000A6
```

Returns only the unit with the ID 110000A6

### EXAMPLE 3

```powershell
Get-uRADMonitorDevice | Where-Object { $_.status -eq 1 } | Select-Object id, city, last_temperature
```

Returns the online units with their last temperature

## PARAMETERS

### -DeviceId

Defines the ID of the units to return, such as 110000A6

The filter is applied to the response, wildcards such as 11* are supported
Multiple IDs can be defined

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases:
- Id
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Raw

Returns the response of the API as is

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoint : GET /devices


## RELATED LINKS

- [](https://celerium.github.io/Celerium.uRADMonitor/site/Devices/Get-uRADMonitorDevice.html)
