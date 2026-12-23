---
document type: cmdlet
external help file: Celerium.uRADMonitor-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Export-uRADMonitorModuleSettings.html
Locale: en-US
Module Name: Celerium.uRADMonitor
parent: PUT
PlatyPS schema version: 2024-05-01
title: Export-uRADMonitorModuleSettings
---

# Export-uRADMonitorModuleSettings

## SYNOPSIS

Exports the uRADMonitor BaseURI & API configuration information to file

## SYNTAX

### Set (Default)

```
Export-uRADMonitorModuleSettings [[-ConfigPath] <string>] [[-ConfigFile] <string>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Export-URMModuleSettings

## DESCRIPTION

The Export-uRADMonitorModuleSettings cmdlet exports the uRADMonitor BaseURI, user ID, & user key
configuration information to file

Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your user key
in a format that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
This means that you cannot copy your configuration file to another computer or user account and expect it to work

On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the URADMONITOR_BASE_URI,
URADMONITOR_USER_ID, & URADMONITOR_USER_KEY environment variables or a secret store instead

## EXAMPLES

### EXAMPLE 1

```powershell
Export-uRADMonitorModuleSettings
```

Validates that the BaseURI, user ID, & user key are set then exports their values
to the current user's uRADMonitor configuration file located at:
    $env:USERPROFILE\Celerium.uRADMonitor\config.psd1

### EXAMPLE 2

```powershell
Export-uRADMonitorModuleSettings -ConfigPath C:\Celerium.uRADMonitor -ConfigFile MyConfig.psd1
```

Validates that the BaseURI, user ID, & user key are set then exports their values
to the current user's uRADMonitor configuration file located at:
    C:\Celerium.uRADMonitor\MyConfig.psd1

## PARAMETERS

### -ConfigFile

Define the name of the uRADMonitor configuration file

By default the configuration file is named:
    config.psd1

```yaml
Type: System.String
DefaultValue: config.psd1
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

### -ConfigPath

Define the location to store the uRADMonitor configuration file

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.uRADMonitor

```yaml
Type: System.String
DefaultValue: $(Join-Path -Path $Home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.uRADMonitor"}else{".Celerium.uRADMonitor"}) )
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

- [](https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Export-uRADMonitorModuleSettings.html)
