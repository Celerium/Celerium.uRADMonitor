---
document type: cmdlet
external help file: Celerium.uRADMonitor-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Invoke-uRADMonitorRequest.html
Locale: en-US
Module Name: Celerium.uRADMonitor
parent: GET
PlatyPS schema version: 2024-05-01
title: Invoke-uRADMonitorRequest
---

# Invoke-uRADMonitorRequest

## SYNOPSIS

Makes an API request to uRADMonitor

## SYNTAX

### Api (Default)

```
Invoke-uRADMonitorRequest -ResourceURI <string> [-Method <string>] [-Data <Object>]
 [-TimeoutSec <int>] [<CommonParameters>]
```

### Local

```
Invoke-uRADMonitorRequest -LocalUri <string> [-Method <string>] [-Data <Object>] [-TimeoutSec <int>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Invoke-URMRequest

## DESCRIPTION

The Invoke-uRADMonitorRequest cmdlet invokes an API request to the uRADMonitor REST API
or to the local web server of a uRADMonitor unit

This is an internal function that is used by all public functions

API requests are authenticated with the X-User-id & X-User-hash headers that are built from
the user ID & user key defined by Add-uRADMonitorAPIKey.
The headers are never written to the
verbose output, error messages, or the debug variable

Local requests are sent to the unit with plain http & do not use any authentication

GET requests to the API are read-only & are retried when the server is temporarily unavailable.
Any other request is a write request and is never retried, local requests are never retried

## EXAMPLES

### EXAMPLE 1

```powershell
Invoke-uRADMonitorRequest -ResourceURI '/devices'
```

Returns the uRADMonitor units of the user that is defined by Add-uRADMonitorAPIKey

### EXAMPLE 2

```powershell
Invoke-uRADMonitorRequest -ResourceURI '/devices/110000A6/temperature/3600'
```

Returns the temperature measurements of the last hour of the unit with the ID 110000A6

### EXAMPLE 3

```powershell
Invoke-uRADMonitorRequest -LocalUri 'http://172.22.10.50/j' -TimeoutSec 5
```

Returns the local json data of a unit, no credentials are needed

## PARAMETERS

### -Data

Optional object to send as the JSON request body

A string is sent as is and must already be JSON, any other object is converted to JSON

```yaml
Type: System.Object
DefaultValue: ''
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

### -LocalUri

Defines the full http uri of a uRADMonitor unit on the local network, such as http://172.22.10.50/j

When used the base URI & the API credentials are not used

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Local
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Method

Defines the type of API method to use

Allowed values:
'GET', 'POST', 'PUT', 'PATCH', 'DELETE'

```yaml
Type: System.String
DefaultValue: GET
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

### -ResourceURI

Defines the resource uri (url) path to use when creating the API call

The path is appended to the base URI defined by Add-uRADMonitorBaseURI

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Api
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -TimeoutSec

Defines how many seconds to wait for a response before the request fails

Default value: 30

```yaml
Type: System.Int32
DefaultValue: 30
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

- [](https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Invoke-uRADMonitorRequest.html)
