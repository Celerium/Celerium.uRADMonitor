function Get-uRADMonitorDeviceData {
<#
    .SYNOPSIS
        Gets the measurements of a uRADMonitor unit

    .DESCRIPTION
        The Get-uRADMonitorDeviceData cmdlet invokes the GET method of the
        /devices/{id}/{sensor}/{startinterval}/{stopinterval} endpoint

        Returns the measurements of one sensor (or every sensor with the special sensor name "all")
        for a period of time. The period is defined with either the number of seconds from now
        (StartInterval & StopInterval) or with dates (StartTime & EndTime)

        An empty result is returned when the unit has no data for the period

        uRADMonitor limits the period to 2 months for a single sensor & to 24 hours for "all" sensors
        Every call counts towards the hourly & daily limits of the uRADMonitor Shield

        The unix timestamp time is also returned as the UTC date DateTimeUtc & the DeviceId is added to
        every measurement, use -Raw to return the response as is

    .PARAMETER DeviceId
        Defines the ID of the unit, such as 110000A6

    .PARAMETER Sensor
        Defines the name of the sensor, such as temperature, humidity, co2, or pm25
        Use Get-uRADMonitorDeviceSensor to list the sensors of a unit

        The special sensor name "all" returns every sensor of the unit

        Default value: all

    .PARAMETER StartInterval
        Defines the number of seconds from now to get data from

        Example: 3600 returns the data of the last hour

    .PARAMETER StopInterval
        Defines the number of seconds from now to get data to, it must be smaller than the StartInterval

        When not defined the current moment is used

    .PARAMETER StartTime
        Defines the date to get data from, it is converted to the number of seconds from now

    .PARAMETER EndTime
        Defines the date to get data to, it is converted to the number of seconds from now

        When not defined the current moment is used

    .PARAMETER Raw
        Returns the response of the API as is

    .EXAMPLE
        Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor temperature -StartInterval 3600

        Returns the temperature measurements of the last hour

    .EXAMPLE
        Get-uRADMonitorDeviceData -DeviceId 110000A6 -StartInterval 7200 -StopInterval 3600

        Returns the measurements of every sensor between 2 hours ago & 1 hour ago

    .EXAMPLE
        Get-uRADMonitorDeviceData -DeviceId 110000A6 -Sensor cpm -StartTime (Get-Date).AddDays(-1)

        Returns the measurements of the last day

    .EXAMPLE
        Get-uRADMonitorDevice | Get-uRADMonitorDeviceData -Sensor temperature -StartInterval 600

        Returns the temperature measurements of the last 10 minutes of every unit of the user

    .NOTES
        Endpoint : GET /devices/{id}/{sensor}/{startinterval}/{stopinterval}

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Measurements/Get-uRADMonitorDeviceData.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Interval')]
    [Alias('Get-URMDeviceData')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('Id')]
        [ValidatePattern('^[0-9A-Za-z]{1,16}$')]
        [string]$DeviceId,

        [Parameter(Mandatory = $false, Position = 1)]
        [ValidatePattern('^[0-9A-Za-z_]{1,32}$')]
        [string]$Sensor = 'all',

        [Parameter(Mandatory = $true, ParameterSetName = 'Interval')]
        [ValidateRange(1, [int]::MaxValue)]
        [int]$StartInterval,

        [Parameter(Mandatory = $false, ParameterSetName = 'Interval')]
        [ValidateRange(0, [int]::MaxValue)]
        [int]$StopInterval,

        [Parameter(Mandatory = $true, ParameterSetName = 'DateRange')]
        [datetime]$StartTime,

        [Parameter(Mandatory = $false, ParameterSetName = 'DateRange')]
        [datetime]$EndTime,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName = $MyInvocation.MyCommand.Name

        # Seconds between now & a moment in the past
        function ConvertTo-SecondsAgo {
            param ([datetime]$Date)
            return [int][Math]::Max(0, [Math]::Ceiling(([datetime]::UtcNow - $Date.ToUniversalTime()).TotalSeconds))
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        if ($PSCmdlet.ParameterSetName -eq 'DateRange') {
            $Start  = ConvertTo-SecondsAgo -Date $StartTime
            $Stop   = if ($PSBoundParameters.ContainsKey('EndTime')) { ConvertTo-SecondsAgo -Date $EndTime } else { 0 }
        }
        else {
            $Start  = $StartInterval
            $Stop   = if ($PSBoundParameters.ContainsKey('StopInterval')) { $StopInterval } else { 0 }
        }

        if ($Start -le $Stop) {
            throw "The start of the period must be before the end of the period - Start [ $Start ] seconds ago, End [ $Stop ] seconds ago"
        }

        $MaxDays = if ($Sensor -eq 'all') { 1 } else { 60 }
        if (($Start - $Stop) -gt ($MaxDays * 86400)) {
            Write-Warning "uRADMonitor only returns up to $MaxDays day(s) of data for the sensor [ $Sensor ], the request is likely to fail or to be incomplete"
        }

        $ResourceUri = '/devices/{0}/{1}/{2}' -f [System.Uri]::EscapeDataString($DeviceId), [System.Uri]::EscapeDataString($Sensor), $Start
        if ($Stop -gt 0) { $ResourceUri += "/$Stop" }

        $Measurements = @(Invoke-uRADMonitorRequest -Method GET -ResourceURI $ResourceUri)

        if ($Raw) { return $Measurements }

        foreach ($Measurement in $Measurements) {

            $Measurement | Add-Member -NotePropertyName 'DeviceId' -NotePropertyValue $DeviceId -Force

            if ($Measurement.PSObject.Properties['time'] -and "$($Measurement.time)" -match '^\d+$') {
                $Utc = [DateTimeOffset]::FromUnixTimeSeconds([int64]$Measurement.time).UtcDateTime
                $Measurement | Add-Member -NotePropertyName 'DateTimeUtc' -NotePropertyValue $Utc -Force
            }

            $Measurement

        }

    }

    end {}

}
