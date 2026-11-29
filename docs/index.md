---
Module Name: Celerium.uRADMonitor
online version: https://github.com/Celerium/Celerium.uRADMonitor
title: Home
has_children: true
layout: default
nav_order: 1
---

<h1 align="center">
  <br>
  <a href="https://www.uradmonitor.com"><img src="https://raw.githubusercontent.com/Celerium/Celerium.uRADMonitor/refs/heads/main/.github/images/PoSHGallery_Celerium.uRADMonitor.png" alt="Celerium.uRADMonitor" width="200"></a>
  <br>
  Celerium.uRADMonitor
  <br>
</h1>

[![CI][CI-shield]][CI-url]
[![GitHub_Pages][GitHub_Pages-shield]][GitHub_Pages-url]

[![PoshGallery_Version][PoshGallery_Version-shield]][PoshGallery_Version-url]
[![PoshGallery_Platforms][PoshGallery_Platforms-shield]][PoshGallery_Platforms-url]
[![PoshGallery_Downloads][PoshGallery_Downloads-shield]][PoshGallery_Downloads-url]
[![codeSize][codeSize-shield]][codeSize-url]

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<a name="readme-top"></a>

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://www.uradmonitor.com">
    <img src="https://raw.githubusercontent.com/Celerium/Celerium.uRADMonitor/refs/heads/main/.github/images/PoSHGitHub_Celerium.uRADMonitor.png" alt="Logo" width="200">
  </a>

  <p align="center">
    <a href="https://www.powershellgallery.com/packages/Celerium.uRADMonitor" target="_blank">PowerShell Gallery</a>
    ·
    <a href="https://github.com/Celerium/Celerium.uRADMonitor/issues/new/choose" target="_blank">Report Bug</a>
    ·
    <a href="https://github.com/Celerium/Celerium.uRADMonitor/issues/new/choose" target="_blank">Request Feature</a>
  </p>
</div>

---

## About The Project

The [Celerium.uRADMonitor](https://www.powershellgallery.com/packages/Celerium.uRADMonitor) PowerShell wrapper offers a way to read data from the [uRADMonitor](https://www.uradmonitor.com) REST API (v1) and from the local web server of a uRADMonitor unit. This module serves to abstract away the details of interacting with uRADMonitor's API endpoints in such a way that is consistent with PowerShell nomenclature. This gives radiation & air quality enthusiasts, system administrators, and PowerShell developers a convenient and familiar way of using uRADMonitor's data to create documentation scripts, automation, dashboards, and integrations.

- :book: **Celerium.uRADMonitor** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.uRADMonitor/)
- :book: uRADMonitor's API documentation is the [uRADMonitor server specifications](https://www.uradmonitor.com/wp-content/uploads/2025/02/uRADMonitor_server_specs_03_compressed.pdf)

Every endpoint of the public uRADMonitor API is tracked in the [endpoints.csv](https://github.com/Celerium/Celerium.uRADMonitor/blob/main/docs/endpoints.csv) file.

:information_source: The public uRADMonitor API is read-only (GET). The upload, dashboard, & hardware management calls are private to the uRADMonitor system and are not part of this module.

In order to maintain PowerShell best practices, only approved verbs are used and PowerShell's `verb-noun` nomenclature is respected. Each noun is prefixed with `uRADMonitor` in an attempt to prevent naming problems.

- GET -> `Get-`
- POST -> `New-`
- PUT\PATCH -> `Set-`
- DELETE -> `Remove-`

For example, one might access the `/devices` endpoint by running the following PowerShell command:

```posh
Get-uRADMonitorDevice
```

- Function names are built from the endpoint, such as `/devices/{id}` is `Get-uRADMonitorDeviceSensor`
- Every function (public & private) also has a short alias that replaces `uRADMonitor` with `URM`, such as `Get-URMDevice` & `Add-URMAPIKey`. All aliases match the pattern `*-URM*`
- All commands, parameters, & variables use PascalCase, such as `DeviceId`, `StartInterval`, & `IPAddress`
- Dates are real dates, `-StartTime (Get-Date).AddDays(-1)`, and are converted to the number of seconds from now that the API expects
- The unix timestamps of the API are also returned as UTC dates, such as `TimeLastUtc` & `DateTimeUtc`. Use `-Raw` to get the response of the API as is
- uRADMonitor reports some problems, such as bad credentials, with a `200` status code & `{"error":"message"}`. The module turns those into errors
- Every uRADMonitor server call is limited by the [uRADMonitor Shield](https://www.uradmonitor.com/wp-content/uploads/2025/02/uRADMonitor_server_specs_03_compressed.pdf) (hourly & daily limits per IP address). A rate limited response (`429`) is never retried, reduce your polling interval instead. The best way to get the latest values is `Get-uRADMonitorDevice`, the `last_XX` properties hold the last value of every sensor

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Install

This module can be installed directly from the [PowerShell Gallery](https://www.powershellgallery.com/packages/Celerium.uRADMonitor) with the following command:

```posh
Install-Module -Name Celerium.uRADMonitor
```

- :information_source: This module supports Windows PowerShell 5.1 and PowerShell 7+ on Windows, Linux, & macOS. Every change is tested on all of them by the [CI workflow](https://github.com/Celerium/Celerium.uRADMonitor/blob/main/.github/workflows/ci.yml).
- :information_source: If you are running an older version of PowerShell, or if PowerShellGet is unavailable, you can manually download the *main* branch and place the latest version of *Celerium.uRADMonitor* from the build folder into the *(default)* `C:\Program Files\WindowsPowerShell\Modules` folder.

**Celerium.uRADMonitor** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.uRADMonitor/)

- A full list of functions can be retrieved by running `Get-Command -Module Celerium.uRADMonitor`.
- Help info and a list of parameters can be found by running `Get-Help <command name>`, such as:

```posh
Get-Help Get-uRADMonitorDeviceData
Get-Help Get-uRADMonitorDeviceData -Full
```

- Use wildcards (or the `URM` alias) to find the function for an endpoint:

```posh
Get-Command -Module Celerium.uRADMonitor -Name *Device*
Get-Command -Name *-URM*
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Initial Setup

After installing this module, you will need to configure your *API data* that is used to talk with the uRADMonitor API. The local data of a unit does not need any of this.

1. Get your **user ID** & **user key** from the API tab of the [uRADMonitor dashboard](https://www.uradmonitor.com/dashboard)
   <br>

2. [**optional**] Run `Add-uRADMonitorBaseURI`
   - The main uRADMonitor server `https://data.uradmonitor.com/api/v1` is used by default, the redundant server is `https://data2.uradmonitor.com/api/v1`. Only `https` is supported
   <br>

3. Run `Add-uRADMonitorAPIKey -UserId 12345`
   - It will prompt you to enter your **user key** as a secure string, or use `Add-uRADMonitorAPIKey -UserId 12345 -ApiKey 'key'`
   - The user ID is sent in the `X-User-id` header & the user key in the `X-User-hash` header, the module never writes the user key to the verbose output, error messages, or the debug variables
   <br>

4. [**optional**] Run `Test-uRADMonitorAPIKey`
   - Makes a single GET request to the `/devices` endpoint to validate the base uri & credentials
   <br>

5. [**optional**] Run `Export-uRADMonitorModuleSettings`
   - This will create a config file at `%UserProfile%\Celerium.uRADMonitor` that holds the *base uri*, *user ID*, & *user key* information.
   - Next time you run `Import-Module -Name Celerium.uRADMonitor`, this configuration file will automatically be loaded.
   - :warning: Exporting module settings encrypts your user key in a format that can **only be unencrypted by the user principal** that encrypted the secret. It makes use of .NET DPAPI, which for Windows uses reversible encrypted tied to your user principal. This means that you **cannot copy** your configuration file to another computer or user account and expect it to work.
   - :warning: However in Linux\Unix operating systems the secret keys are more obfuscated than encrypted so it is recommend to use environment variables or a more secure & cross-platform storage method.

**Environment variables** (recommended for CI\CD, Linux, & macOS) are loaded when the module is imported and take precedence over the configuration file:

```posh
$env:URADMONITOR_USER_ID    = '12345'
$env:URADMONITOR_USER_KEY   = 'your-user-key'
# $env:URADMONITOR_BASE_URI = 'https://data.uradmonitor.com/api/v1'
Import-Module -Name Celerium.uRADMonitor
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

Calling an API endpoint is as simple as running its `Get-uRADMonitor*` function.

```posh
# Every unit of the user with the last value of every sensor
Get-uRADMonitorDevice

# A single unit (wildcards are supported)
Get-uRADMonitorDevice -DeviceId 110000A6

# The sensors of a unit
Get-uRADMonitorDeviceSensor -DeviceId 110000A6

# The temperature of the last hour (the period is defined in seconds from now)
Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor temperature -StartInterval 3600

# Every sensor between 2 hours ago & 1 hour ago
Get-uRADMonitorDeviceData -DeviceId 110000A6 -StartInterval 7200 -StopInterval 3600

# The radiation (cpm) of the last day by using dates
Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor cpm -StartTime (Get-Date).AddDays(-1)

# The last temperature of every unit that is online
Get-uRADMonitorDevice | Where-Object { $_.status -eq 1 } | Select-Object id, city, last_temperature

# The temperature of the last 10 minutes of every unit
Get-uRADMonitorDevice | Get-uRADMonitorDeviceData -Sensor temperature -StartInterval 600
```

- uRADMonitor returns up to 2 months of data for a single sensor & up to 24 hours of data for every sensor (`-Sensor all`)
- The full list of endpoints & their functions is tracked in the [endpoints.csv](https://github.com/Celerium/Celerium.uRADMonitor/blob/main/docs/endpoints.csv) file and on [Github Pages](https://celerium.github.io/Celerium.uRADMonitor/).
- Example scripts can be found in the [examples](https://github.com/Celerium/Celerium.uRADMonitor/tree/main/examples) folder of this repository. They only use read-only requests.

### Local data

uRADMonitor units also serve their own data as json from a web server on the local network. `Get-uRADMonitorLocalData` reads it, **no API credentials are needed** & the uRADMonitor API is not used:

```posh
# http://172.22.10.50/j
Get-uRADMonitorLocalData -IPAddress 172.22.10.50

IPAddress   : 172.22.10.50
id          : 110000A6
type        : 1
detector    : SBM20
cpm         : 16
temperature : 8.5
uptime      : 4240269

# Multiple units, a different timeout, or the response of the unit as is
'172.22.10.50', '172.22.10.51' | Get-uRADMonitorLocalData -TimeoutSec 5
Get-uRADMonitorLocalData -IPAddress 172.22.10.50 -Raw
```

- The unit is only reachable from its own network & it is only read over `http`, nothing is ever sent to a unit
- A unit that does not respond writes an error & the next unit is read

### Supported functions

The module has **4** public functions in **3** categories that cover every endpoint of the public uRADMonitor API & of the local web server of a unit. All of them are read-only `Get-` functions.

|Category    |EndpointUri                                                       |Method|Function                       |Example                         |
|------------|------------------------------------------------------------------|------|-------------------------------|--------------------------------|
|Devices     |/devices                                                          |GET   |Get-uRADMonitorDevice          |Invoke-DeviceOverviewExample    |
|Devices     |/devices/{id}                                                     |GET   |Get-uRADMonitorDeviceSensor    |Invoke-DeviceOverviewExample    |
|Measurements|/devices/{id}/{sensor}/{startinterval}/{stopinterval}             |GET   |Get-uRADMonitorDeviceData      |Invoke-DeviceDataExportExample  |
|Local       |http://{IPAddress}/j                                              |GET   |Get-uRADMonitorLocalData       |Invoke-LocalDataExample         |

### Upgrading from 1.0.x

Version 1.1.0 has no breaking changes:

- The user key environment variable is now `URADMONITOR_USER_KEY`, the older `URADMONITOR_API_KEY` is still accepted when `URADMONITOR_USER_KEY` is not set
- The base URI parameter is spelled `-BaseURI` like every other Celerium module (PowerShell parameters are not case sensitive, `-BaseUri` keeps working)
- The documentation is generated with `Microsoft.PowerShell.PlatyPS` & now includes external help (`Get-Help` works offline)

### Development

The module is built from the files in this repository with the scripts in the [build](https://github.com/Celerium/Celerium.uRADMonitor/tree/main/build) folder. The same steps are run by the GitHub Actions workflows in [.github/workflows](https://github.com/Celerium/Celerium.uRADMonitor/tree/main/.github/workflows) on Windows PowerShell 5.1, PowerShell 7+ on Windows, Linux, & macOS.

|Script                           |Description                                                                                                           |
|---------------------------------|----------------------------------------------------------------------------------------------------------------------|
|Install-Prerequisites.ps1        |Installs (the latest stable) ModuleBuilder, Pester, Microsoft.PowerShell.PlatyPS, & PSScriptAnalyzer                  |
|Update-ModuleManifestExports.ps1 |Syncs the `NestedModules`, `FunctionsToExport`, & `AliasesToExport` of the manifest with the files (`-Check` for CI)  |
|Invoke-ModuleBuild.ps1           |Syncs the manifest exports, then builds the module into `build/Celerium.uRADMonitor/<version>` (one .psd1 & one .psm1)|
|Invoke-PesterTests.ps1           |Runs the Pester tests against the source or built module                                                              |
|Invoke-HelpContent.ps1           |Regenerates the GitHub pages documentation (`docs/site`) & the external help (`docs/en-US`) with PlatyPS v1           |
|Publish-CeleriumModule.ps1       |Publishes the built module to the PowerShell Gallery                                                                  |

```posh
./build/Install-Prerequisites.ps1
./build/Update-ModuleManifestExports.ps1
./build/Invoke-ModuleBuild.ps1 -Version 1.1.0
./build/Invoke-PesterTests.ps1 -Version 1.1.0 -BuildTarget built
```

When a function is added, renamed, or removed run `./build/Update-ModuleManifestExports.ps1` (the build also runs it) and add the endpoint to `docs/endpoints.csv`.

uRADMonitor does not publish an OpenAPI spec (the API is documented in a PDF), so the public functions are written by hand and there are no spec download or compare scripts.

**Live tests** make a few real, read-only GET requests to the uRADMonitor API (at most 10, 500 ms apart) and are only run when the `Live` tag is included. Every uRADMonitor endpoint requires a user ID & user key, so without credentials only the unauthenticated checks run (the API is reachable & rejects credentials that are not valid). The other live tests need the following environment variables, the local data test also needs `URADMONITOR_LOCAL_IP` (a unit on your network) and is skipped without it:

```posh
$env:URADMONITOR_USER_ID    = '12345'
$env:URADMONITOR_USER_KEY   = 'your-user-key'
$env:URADMONITOR_DEVICE_ID  = '110000A6'
# $env:URADMONITOR_LOCAL_IP = '172.22.10.50'
./build/Invoke-PesterTests.ps1 -Version 1.1.0 -IncludeTag Live -ExcludeTag Online
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Contributing

Contributions are what makes the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

See the [CONTRIBUTING](https://github.com/Celerium/Celerium.uRADMonitor/blob/main/.github/CONTRIBUTING.md) guide for more information about contributing.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT license. See [LICENSE](https://github.com/Celerium/Celerium.uRADMonitor/blob/main/LICENSE) for more information.

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->

[CI-shield]:                        https://img.shields.io/github/actions/workflow/status/Celerium/Celerium.uRADMonitor/ci.yml?style=for-the-badge&label=CI
[CI-url]:                           https://github.com/Celerium/Celerium.uRADMonitor/actions/workflows/ci.yml

[GitHub_Pages-shield]:              https://img.shields.io/github/actions/workflow/status/celerium/Celerium.uRADMonitor/pages%2Fpages-build-deployment?style=for-the-badge&label=GitHub%20Pages
[GitHub_Pages-url]:                 https://github.com/Celerium/Celerium.uRADMonitor/actions/workflows/pages/pages-build-deployment

[GitHub_License-shield]:            https://img.shields.io/github/license/celerium/Celerium.uRADMonitor?style=for-the-badge
[GitHub_License-url]:               https://github.com/Celerium/Celerium.uRADMonitor/blob/main/LICENSE

[PoshGallery_Version-shield]:       https://img.shields.io/powershellgallery/v/Celerium.uRADMonitor?include_prereleases&style=for-the-badge
[PoshGallery_Version-url]:          https://www.powershellgallery.com/packages/Celerium.uRADMonitor

[PoshGallery_Platforms-shield]:     https://img.shields.io/powershellgallery/p/Celerium.uRADMonitor?style=for-the-badge
[PoshGallery_Platforms-url]:        https://www.powershellgallery.com/packages/Celerium.uRADMonitor

[PoshGallery_Downloads-shield]:     https://img.shields.io/powershellgallery/dt/Celerium.uRADMonitor?style=for-the-badge
[PoshGallery_Downloads-url]:        https://www.powershellgallery.com/packages/Celerium.uRADMonitor

[codeSize-shield]:                  https://img.shields.io/github/repo-size/celerium/Celerium.uRADMonitor?style=for-the-badge
[codeSize-url]:                     https://github.com/Celerium/Celerium.uRADMonitor

[contributors-shield]:              https://img.shields.io/github/contributors/celerium/Celerium.uRADMonitor?style=for-the-badge
[contributors-url]:                 https://github.com/Celerium/Celerium.uRADMonitor/graphs/contributors

[forks-shield]:                     https://img.shields.io/github/forks/celerium/Celerium.uRADMonitor?style=for-the-badge
[forks-url]:                        https://github.com/Celerium/Celerium.uRADMonitor/network/members

[stars-shield]:                     https://img.shields.io/github/stars/celerium/Celerium.uRADMonitor?style=for-the-badge
[stars-url]:                        https://github.com/Celerium/Celerium.uRADMonitor/stargazers

[issues-shield]:                    https://img.shields.io/github/issues/Celerium/Celerium.uRADMonitor?style=for-the-badge
[issues-url]:                       https://github.com/Celerium/Celerium.uRADMonitor/issues
