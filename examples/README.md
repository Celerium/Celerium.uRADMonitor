############
#   Info   #
############

# David Schulte (Celerium)
# Automation & Samples

A place for uRADMonitor's user community to learn ways of automating their radiation & air quality monitoring

Every example only uses read-only (GET) requests. Set your user ID & user key with `Add-uRADMonitorAPIKey` (or the `URADMONITOR_USER_ID` & `URADMONITOR_USER_KEY` environment variables) or use the `-UserId` & `-ApiKey` parameters of the scripts. The local data example does not need any credentials.

|Script                              |Description                                                                       |
|------------------------------------|----------------------------------------------------------------------------------|
|Invoke-DeviceOverviewExample.ps1    |Shows the status, location, last sensor values, & sensors of the units of a user  |
|Invoke-DeviceDataExportExample.ps1  |Returns (and optionally exports to CSV) the measurements of a unit                |
|Invoke-LocalDataExample.ps1         |Reads the local json data (`http://<IPAddress>/j`) of one or more units           |

uRADMonitor documentation:

- [uRADMonitor server specifications (backend, API, & frontend)](https://www.uradmonitor.com/wp-content/uploads/2025/02/uRADMonitor_server_specs_03_compressed.pdf)
- [uRADMonitor dashboard (user ID & user key)](https://www.uradmonitor.com/dashboard)
- [uRADMonitor](https://www.uradmonitor.com)
