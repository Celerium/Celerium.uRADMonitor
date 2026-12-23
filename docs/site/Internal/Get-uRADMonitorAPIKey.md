---
document type: cmdlet
external help file: Celerium.uRADMonitor-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Get-uRADMonitorAPIKey.html
Locale: en-US
Module Name: Celerium.uRADMonitor
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-uRADMonitorAPIKey
---

# Get-uRADMonitorAPIKey

## SYNOPSIS

Gets the uRADMonitor user key or user ID

## SYNTAX

### Index (Default)

```
Get-uRADMonitorAPIKey [-AsPlainText] [-UserId] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-URMAPIKey

## DESCRIPTION

The Get-uRADMonitorAPIKey cmdlet gets the uRADMonitor user key (or user ID)
from the global variables

By default the user key is returned as a SecureString

## EXAMPLES

### EXAMPLE 1

```powershell
Get-uRADMonitorAPIKey
```

Gets the user key and returns it as a SecureString

### EXAMPLE 2

```powershell
Get-uRADMonitorAPIKey -AsPlainText
```

Gets the user key and returns it as plain text

### EXAMPLE 3

```powershell
Get-uRADMonitorAPIKey -UserId
```

Returns the user ID that is stored with Add-uRADMonitorAPIKey

## PARAMETERS

### -AsPlainText

Decrypt and return the user key in plain text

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

### -UserId

Returns the user ID instead of the user key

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

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Get-uRADMonitorAPIKey.html)
