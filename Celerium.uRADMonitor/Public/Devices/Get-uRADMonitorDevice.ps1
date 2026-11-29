function Get-uRADMonitorDevice {
<#
    .SYNOPSIS
        Gets the uRADMonitor units of the user

    .DESCRIPTION
        The Get-uRADMonitorDevice cmdlet invokes the GET method of the /devices endpoint (devices)

        Returns the summary of every uRADMonitor unit the user is either the owner of or has
        global access to, including the location, the status, & the last (last_XX) and average (avg_XX)
        value of every sensor

        Fetching only this list & using the last_XX values is the recommended method to get data
        as it uses the least amount of uRADMonitor server resources

        The unix timestamps timefirst & timelast are also returned as the UTC dates
        TimeFirstUtc & TimeLastUtc, use -Raw to return the response as is

    .PARAMETER DeviceId
        Defines the ID of the units to return, such as 110000A6

        The filter is applied to the response, wildcards such as 11* are supported
        Multiple IDs can be defined

    .PARAMETER Raw
        Returns the response of the API as is

    .EXAMPLE
        Get-uRADMonitorDevice

        Returns every uRADMonitor unit of the user

    .EXAMPLE
        Get-uRADMonitorDevice -DeviceId 110000A6

        Returns only the unit with the ID 110000A6

    .EXAMPLE
        Get-uRADMonitorDevice | Where-Object { $_.status -eq 1 } | Select-Object id, city, last_temperature

        Returns the online units with their last temperature

    .NOTES
        Endpoint : GET /devices

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Devices/Get-uRADMonitorDevice.html
#>

    [CmdletBinding()]
    [Alias('Get-URMDevice')]
    param (
        [Parameter(Mandatory = $false)]
        [Alias('Id')]
        [string[]]$DeviceId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName = $MyInvocation.MyCommand.Name

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Devices = @(Invoke-uRADMonitorRequest -Method GET -ResourceURI '/devices')

        if ($DeviceId) {
            $Devices = @($Devices | Where-Object { $Device = $_; $DeviceId | Where-Object { "$($Device.id)" -like $_ } })
        }

        if ($Raw) { return $Devices }

        foreach ($Device in $Devices) {

            foreach ($Property in 'timefirst', 'timelast') {
                if ($Device.PSObject.Properties[$Property] -and "$($Device.$Property)" -match '^\d+$') {
                    $Name = if ($Property -eq 'timefirst') { 'TimeFirstUtc' } else { 'TimeLastUtc' }
                    $Utc  = [DateTimeOffset]::FromUnixTimeSeconds([int64]$Device.$Property).UtcDateTime
                    $Device | Add-Member -NotePropertyName $Name -NotePropertyValue $Utc -Force
                }
            }

            $Device

        }

    }

    end {}

}
