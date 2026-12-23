---
document type: cmdlet
external help file: Celerium.uRADMonitor-Help.xml
grand_parent: Devices
HelpUri: https://celerium.github.io/Celerium.uRADMonitor/site/Devices/Get-uRADMonitorDeviceSensor.html
Locale: en-US
Module Name: Celerium.uRADMonitor
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-uRADMonitorDeviceSensor
---

# Get-uRADMonitorDeviceSensor

## SYNOPSIS

Gets the sensors of a uRADMonitor unit

## SYNTAX

### __AllParameterSets

```
Get-uRADMonitorDeviceSensor [-DeviceId] <string> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-URMDeviceSensor

## DESCRIPTION

The Get-uRADMonitorDeviceSensor cmdlet invokes the GET method of the /devices/{id} endpoint (devices/[ID])

Returns the list of sensors that are supported by the unit including the unit of measure,
the special sensor name "all" can be used with Get-uRADMonitorDeviceData to get every sensor at once

## EXAMPLES

### EXAMPLE 1

```powershell
Get-uRADMonitorDeviceSensor -DeviceId 110000A6
```

Returns the sensors of the unit with the ID 110000A6

### EXAMPLE 2

```powershell
Get-uRADMonitorDevice | Get-uRADMonitorDeviceSensor
```

Returns the sensors of every unit of the user

## PARAMETERS

### -DeviceId

Defines the ID of the unit, such as 110000A6

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- Id
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: true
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /devices/{id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.uRADMonitor/site/Devices/Get-uRADMonitorDeviceSensor.html)
