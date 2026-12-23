---
document type: cmdlet
external help file: Celerium.uRADMonitor-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Add-uRADMonitorAPIKey.html
Locale: en-US
Module Name: Celerium.uRADMonitor
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-uRADMonitorAPIKey
---

# Add-uRADMonitorAPIKey

## SYNOPSIS

Sets your user ID & user key used to authenticate API calls

## SYNTAX

### AsPlainText (Default)

```
Add-uRADMonitorAPIKey -UserId <string> [-ApiKey <string>] [<CommonParameters>]
```

### AsSecureString

```
Add-uRADMonitorAPIKey -UserId <string> -ApiKeySecureString <securestring> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Add-URMAPIKey
  - Set-uRADMonitorAPIKey
  - Set-URMAPIKey

## DESCRIPTION

The Add-uRADMonitorAPIKey cmdlet sets the user ID & user key which are used to
authenticate API calls made to uRADMonitor

uRADMonitor authenticates a call with the X-User-id & X-User-hash HTTP headers
Both values are displayed in the API tab of the uRADMonitor dashboard:
    https://www.uradmonitor.com/dashboard

The user key is stored in memory as a SecureString, treat it like a password

## EXAMPLES

### EXAMPLE 1

```powershell
Add-uRADMonitorAPIKey -UserId 12345
```

Prompts to enter in the user key which will be stored as a SecureString

### EXAMPLE 2

```powershell
Add-uRADMonitorAPIKey -UserId 12345 -ApiKey 'a1b2c3d4'
```

Converts the string to a SecureString and stores it in the global variable

### EXAMPLE 3

```powershell
'a1b2c3d4' | Add-uRADMonitorAPIKey -UserId 12345
```

The user key is passed in from the pipeline

### EXAMPLE 4

```powershell
Add-uRADMonitorAPIKey -UserId 12345 -ApiKeySecureString (Read-Host -AsSecureString)
```

Stores an existing SecureString object

## PARAMETERS

### -ApiKey

Plain text user key (sent as the X-User-hash header)

If not defined the cmdlet will prompt you to enter the user key which
will be stored as a SecureString

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsPlainText
  Position: Named
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ApiKeySecureString

Input a SecureString object containing the user key

```yaml
Type: System.Security.SecureString
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsSecureString
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -UserId

Defines the uRADMonitor user ID (sent as the X-User-id header)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: true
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

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Add-uRADMonitorAPIKey.html)
