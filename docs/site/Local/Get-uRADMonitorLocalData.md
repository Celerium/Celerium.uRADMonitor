---
document type: cmdlet
external help file: Celerium.uRADMonitor-Help.xml
grand_parent: Local
HelpUri: https://celerium.github.io/Celerium.uRADMonitor/site/Local/Get-uRADMonitorLocalData.html
Locale: en-US
Module Name: Celerium.uRADMonitor
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-uRADMonitorLocalData
---

# Get-uRADMonitorLocalData

## SYNOPSIS

Gets the local data of a uRADMonitor unit

## SYNTAX

### __AllParameterSets

```
Get-uRADMonitorLocalData [-IPAddress] <string[]> [[-TimeoutSec] <int>] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-URMLocalData

## DESCRIPTION

The Get-uRADMonitorLocalData cmdlet gets the json data that a uRADMonitor unit serves
from its own web server on the local network (http://<IPAddress>/j)

The uRADMonitor API & its credentials are not used, no authentication is required

Example of the response of a unit:
    {"data":{"id":"110000A6","type":"1","detector":"SBM20","cpm":16,"temperature":8.50,"uptime":4240269}}

The properties of data are returned together with the IPAddress that was used, use -Raw
to return the response of the unit as is

## EXAMPLES

### EXAMPLE 1

```powershell
Get-uRADMonitorLocalData -IPAddress 172.22.10.50
```

Returns the local data of the unit at 172.22.10.50

### EXAMPLE 2

```powershell
'172.22.10.50', '172.22.10.51' | Get-uRADMonitorLocalData
```

Returns the local data of multiple units

### EXAMPLE 3

```powershell
Get-uRADMonitorLocalData -IPAddress 172.22.10.50 -Raw
```

Returns the response of the unit as is

## PARAMETERS

### -IPAddress

Defines the IP address (or the host name) of the unit

Multiple units can be defined or passed in from the pipeline

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases:
- ComputerName
- HostName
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

Returns the response of the unit as is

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

### -TimeoutSec

Defines how many seconds to wait for the unit to respond

Default value: 10

```yaml
Type: System.Int32
DefaultValue: 10
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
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

### System.String[]

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET http://<IPAddress>/j


## RELATED LINKS

- [](https://celerium.github.io/Celerium.uRADMonitor/site/Local/Get-uRADMonitorLocalData.html)
