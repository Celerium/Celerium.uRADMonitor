---
document type: cmdlet
external help file: Celerium.uRADMonitor-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Get-uRADMonitorModuleSettings.html
Locale: en-US
Module Name: Celerium.uRADMonitor
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-uRADMonitorModuleSettings
---

# Get-uRADMonitorModuleSettings

## SYNOPSIS

Gets the saved uRADMonitor configuration settings

## SYNTAX

### Index (Default)

```
Get-uRADMonitorModuleSettings [[-ConfigPath] <string>] [[-ConfigFile] <string>] [-OpenConfigFile]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-URMModuleSettings

## DESCRIPTION

The Get-uRADMonitorModuleSettings cmdlet gets the saved uRADMonitor configuration settings
from the local system

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.uRADMonitor

## EXAMPLES

### EXAMPLE 1

```powershell
Get-uRADMonitorModuleSettings
```

Gets the contents of the configuration file that was created with the
Export-uRADMonitorModuleSettings

The default location of the uRADMonitor configuration file is:
    $env:USERPROFILE\Celerium.uRADMonitor\config.psd1

### EXAMPLE 2

```powershell
Get-uRADMonitorModuleSettings -ConfigPath C:\Celerium.uRADMonitor -ConfigFile MyConfig.psd1 -OpenConfigFile
```

Opens the configuration file from the defined location in the default editor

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

### -OpenConfigFile

Opens the uRADMonitor configuration file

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

- [](https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Get-uRADMonitorModuleSettings.html)
