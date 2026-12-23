---
document type: cmdlet
external help file: Celerium.uRADMonitor-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Test-uRADMonitorAPIKey.html
Locale: en-US
Module Name: Celerium.uRADMonitor
parent: GET
PlatyPS schema version: 2024-05-01
title: Test-uRADMonitorAPIKey
---

# Test-uRADMonitorAPIKey

## SYNOPSIS

Test the uRADMonitor user ID & user key

## SYNTAX

### Test (Default)

```
Test-uRADMonitorAPIKey [[-BaseURI] <string>] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Test-URMAPIKey

## DESCRIPTION

The Test-uRADMonitorAPIKey cmdlet tests the base URI & credentials that
are defined by the Add-uRADMonitorBaseURI & Add-uRADMonitorAPIKey cmdlets

Helpful when needing to validate general functionality or when using
RMM deployment tools

The test makes a single GET request to the /devices endpoint

uRADMonitor reports bad credentials with a 200 status code & the message {"error":"Authentication failed"},
in that case the StatusCode that is returned is 401

## EXAMPLES

### EXAMPLE 1

```powershell
Test-uRADMonitorAPIKey
```

Tests the base URI & credentials that are defined by the
Add-uRADMonitorBaseURI & Add-uRADMonitorAPIKey cmdlets

### EXAMPLE 2

```powershell
Test-uRADMonitorAPIKey -BaseURI https://data2.uradmonitor.com/api/v1
```

Tests the credentials that were defined by the Add-uRADMonitorAPIKey cmdlet
against the redundant uRADMonitor server

The full test uri in this example is:
    https://data2.uradmonitor.com/api/v1/devices

## PARAMETERS

### -BaseURI

Define the base URI for the uRADMonitor API connection

By default the value used is the one defined by the
Add-uRADMonitorBaseURI function

```yaml
Type: System.String
DefaultValue: $uRADMonitorModuleBaseUri
SupportsWildcards: false
Aliases: []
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

- [](https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Test-uRADMonitorAPIKey.html)
