---
title: Tracking CSV
parent: Home
nav_order: 2
---

# Tracking CSV

When updating the documentation for this project, the tracking CSV plays a huge part in organizing of the markdown documents. Any new functions or endpoints should be added to the tracking CSV when publishing an updated module or documentation version.

{: .warning }
I recommend downloading the CSV from the link provided rather then viewing the table below.

[Tracking CSV](https://github.com/Celerium/Celerium.uRADMonitor/blob/main/docs/endpoints.csv)

---

## CSV markdown table

|Category|EndpointUri|Method|Function|Example|Complete|Notes|
|--------|-----------|------|--------|-------|--------|-----|
|Internal||GET|Invoke-uRADMonitorRequest|N/A|Yes||
|Internal||PUT|Add-uRADMonitorAPIKey|N/A|Yes||
|Internal||GET|Get-uRADMonitorAPIKey|N/A|Yes||
|Internal||DELETE|Remove-uRADMonitorAPIKey|N/A|Yes||
|Internal||GET|Test-uRADMonitorAPIKey|N/A|Yes||
|Internal||PUT|Add-uRADMonitorBaseURI|N/A|Yes||
|Internal||GET|Get-uRADMonitorBaseURI|N/A|Yes||
|Internal||DELETE|Remove-uRADMonitorBaseURI|N/A|Yes||
|Internal||PUT|Export-uRADMonitorModuleSettings|N/A|Yes||
|Internal||GET|Get-uRADMonitorModuleSettings|N/A|Yes||
|Internal||GET|Import-uRADMonitorModuleSettings|N/A|Yes||
|Internal||DELETE|Remove-uRADMonitorModuleSettings|N/A|Yes||
|Devices|/devices|GET|Get-uRADMonitorDevice|Invoke-DeviceOverviewExample|Yes|Authentication required|
|Devices|/devices/{id}|GET|Get-uRADMonitorDeviceSensor|Invoke-DeviceOverviewExample|Yes|Authentication required|
|Measurements|/devices/{id}/{sensor}/{startinterval}|GET|Get-uRADMonitorDeviceData|Invoke-DeviceDataExportExample|Yes|Authentication required|
|Measurements|/devices/{id}/{sensor}/{startinterval}/{stopinterval}|GET|Get-uRADMonitorDeviceData|Invoke-DeviceDataExportExample|Yes|Authentication required; stopinterval is optional|
|Local|/j|GET|Get-uRADMonitorLocalData|Invoke-LocalDataExample|Yes|Local web server of a unit (http://{IPAddress}/j); no authentication|
