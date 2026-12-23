---
document type: cmdlet
external help file: Celerium.uRADMonitor-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Import-uRADMonitorModuleSettings.html
Locale: en-US
Module Name: Celerium.uRADMonitor
parent: GET
PlatyPS schema version: 2024-05-01
title: Import-uRADMonitorModuleSettings
---

# Import-uRADMonitorModuleSettings

## SYNOPSIS

Imports the uRADMonitor BaseURI & API configuration information to the current session

## SYNTAX

### Set (Default)

```
Import-uRADMonitorModuleSettings [[-ConfigPath] <string>] [[-ConfigFile] <string>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Import-URMModuleSettings

## DESCRIPTION

The Import-uRADMonitorModuleSettings cmdlet imports the uRADMonitor BaseURI & API configuration
information stored in the uRADMonitor configuration file to the users current session

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.uRADMonitor

The URADMONITOR_BASE_URI, URADMONITOR_USER_ID, & URADMONITOR_USER_KEY environment variables
are also supported and take precedence over the values stored in the configuration file

The older URADMONITOR_API_KEY environment variable is still accepted when URADMONITOR_USER_KEY is not set

When no base URI is configured the main uRADMonitor server is used:
    https://data.uradmonitor.com/api/v1

## EXAMPLES

### EXAMPLE 1

```powershell
Import-uRADMonitorModuleSettings
```

Validates that the configuration file created with the Export-uRADMonitorModuleSettings cmdlet exists
then imports the stored data into the current users session

The default location of the uRADMonitor configuration file is:
    $env:USERPROFILE\Celerium.uRADMonitor\config.psd1

### EXAMPLE 2

```powershell
Import-uRADMonitorModuleSettings -ConfigPath C:\Celerium.uRADMonitor -ConfigFile MyConfig.psd1
```

Validates that the configuration file created with the Export-uRADMonitorModuleSettings cmdlet exists
then imports the stored data into the current users session

The location of the uRADMonitor configuration file in this example is:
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

Define the location of the uRADMonitor configuration file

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

- [](https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Import-uRADMonitorModuleSettings.html)
