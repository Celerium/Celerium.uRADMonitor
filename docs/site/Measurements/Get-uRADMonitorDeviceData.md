---
document type: cmdlet
external help file: Celerium.uRADMonitor-Help.xml
grand_parent: Measurements
HelpUri: https://celerium.github.io/Celerium.uRADMonitor/site/Measurements/Get-uRADMonitorDeviceData.html
Locale: en-US
Module Name: Celerium.uRADMonitor
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-uRADMonitorDeviceData
---

# Get-uRADMonitorDeviceData

## SYNOPSIS

Gets the measurements of a uRADMonitor unit

## SYNTAX

### Interval (Default)

```
Get-uRADMonitorDeviceData [-DeviceId] <string> [[-Sensor] <string>] -StartInterval <int>
 [-StopInterval <int>] [-Raw] [<CommonParameters>]
```

### DateRange

```
Get-uRADMonitorDeviceData [-DeviceId] <string> [[-Sensor] <string>] -StartTime <datetime>
 [-EndTime <datetime>] [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Get-URMDeviceData

## DESCRIPTION

The Get-uRADMonitorDeviceData cmdlet invokes the GET method of the
/devices/{id}/{sensor}/{startinterval}/{stopinterval} endpoint

Returns the measurements of one sensor (or every sensor with the special sensor name "all")
for a period of time.
The period is defined with either the number of seconds from now
(StartInterval & StopInterval) or with dates (StartTime & EndTime)

An empty result is returned when the unit has no data for the period

uRADMonitor limits the period to 2 months for a single sensor & to 24 hours for "all" sensors
Every call counts towards the hourly & daily limits of the uRADMonitor Shield

The unix timestamp time is also returned as the UTC date DateTimeUtc & the DeviceId is added to
every measurement, use -Raw to return the response as is

## EXAMPLES

### EXAMPLE 1

```powershell
Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor temperature -StartInterval 3600
```

Returns the temperature measurements of the last hour

### EXAMPLE 2

```powershell
Get-uRADMonitorDeviceData -DeviceId 110000A6 -StartInterval 7200 -StopInterval 3600
```

Returns the measurements of every sensor between 2 hours ago & 1 hour ago

### EXAMPLE 3

```powershell
Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor cpm -StartTime (Get-Date).AddDays(-1)
```

Returns the measurements of the last day

### EXAMPLE 4

```powershell
Get-uRADMonitorDevice | Get-uRADMonitorDeviceData -Sensor temperature -StartInterval 600
```

Returns the temperature measurements of the last 10 minutes of every unit of the user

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

### -EndTime

Defines the date to get data to, it is converted to the number of seconds from now

When not defined the current moment is used

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: DateRange
  Position: Named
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

### -Sensor

Defines the name of the sensor, such as temperature, humidity, co2, or pm25
Use Get-uRADMonitorDeviceSensor to list the sensors of a unit

The special sensor name "all" returns every sensor of the unit

Default value: all

```yaml
Type: System.String
DefaultValue: all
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

### -StartInterval

Defines the number of seconds from now to get data from

Example: 3600 returns the data of the last hour

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Interval
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -StartTime

Defines the date to get data from, it is converted to the number of seconds from now

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: DateRange
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -StopInterval

Defines the number of seconds from now to get data to, it must be smaller than the StartInterval

When not defined the current moment is used

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Interval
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

Endpoint : GET /devices/{id}/{sensor}/{startinterval}/{stopinterval}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.uRADMonitor/site/Measurements/Get-uRADMonitorDeviceData.html)
