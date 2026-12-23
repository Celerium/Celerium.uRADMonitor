---
document type: cmdlet
external help file: Celerium.uRADMonitor-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Add-uRADMonitorBaseURI.html
Locale: en-US
Module Name: Celerium.uRADMonitor
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-uRADMonitorBaseURI
---

# Add-uRADMonitorBaseURI

## SYNOPSIS

Sets the base URI for the uRADMonitor API connection

## SYNTAX

### CustomUri (Default)

```
Add-uRADMonitorBaseURI [[-BaseURI] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Add-URMBaseURI
  - Set-uRADMonitorBaseURI
  - Set-URMBaseURI

## DESCRIPTION

The Add-uRADMonitorBaseURI cmdlet sets the base URI which is used
to construct the full URI for all API calls

The base URI includes the API version, the endpoint paths such as
/devices are added by each function

By default the main uRADMonitor server is used:
    https://data.uradmonitor.com/api/v1

A redundant server is available at:
    https://data2.uradmonitor.com/api/v1

## EXAMPLES

### EXAMPLE 1

```powershell
Add-uRADMonitorBaseURI
```

The base URI will use https://data.uradmonitor.com/api/v1

### EXAMPLE 2

```powershell
Add-uRADMonitorBaseURI -BaseURI 'https://data2.uradmonitor.com/api/v1/'
```

The base URI will use https://data2.uradmonitor.com/api/v1

### EXAMPLE 3

```powershell
'https://data.uradmonitor.com/api/v1' | Add-uRADMonitorBaseURI
```

The base URI is passed in from the pipeline

## PARAMETERS

### -BaseURI

Sets the base URI for the uRADMonitor API connection

The base URI must be an absolute https url, a trailing slash is removed
uRADMonitor requires every call to be encrypted with TLS

Default value: https://data.uradmonitor.com/api/v1

```yaml
Type: System.String
DefaultValue: https://data.uradmonitor.com/api/v1
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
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

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Add-uRADMonitorBaseURI.html)
