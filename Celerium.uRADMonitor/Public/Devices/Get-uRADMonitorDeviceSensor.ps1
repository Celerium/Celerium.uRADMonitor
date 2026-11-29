function Get-uRADMonitorDeviceSensor {
<#
    .SYNOPSIS
        Gets the sensors of a uRADMonitor unit

    .DESCRIPTION
        The Get-uRADMonitorDeviceSensor cmdlet invokes the GET method of the /devices/{id} endpoint (devices/[ID])

        Returns the list of sensors that are supported by the unit including the unit of measure,
        the special sensor name "all" can be used with Get-uRADMonitorDeviceData to get every sensor at once

    .PARAMETER DeviceId
        Defines the ID of the unit, such as 110000A6

    .PARAMETER Raw
        Returns the response of the API as is

    .EXAMPLE
        Get-uRADMonitorDeviceSensor -DeviceId 110000A6

        Returns the sensors of the unit with the ID 110000A6

    .EXAMPLE
        Get-uRADMonitorDevice | Get-uRADMonitorDeviceSensor

        Returns the sensors of every unit of the user

    .NOTES
        Endpoint : GET /devices/{id}

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Devices/Get-uRADMonitorDeviceSensor.html
#>

    [CmdletBinding()]
    [Alias('Get-URMDeviceSensor')]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('Id')]
        [ValidatePattern('^[0-9A-Za-z]{1,16}$')]
        [string]$DeviceId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName = $MyInvocation.MyCommand.Name

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Response = Invoke-uRADMonitorRequest -Method GET -ResourceURI ('/devices/' + [System.Uri]::EscapeDataString($DeviceId))

        if ($Raw) { return $Response }

        foreach ($Sensor in $Response.PSObject.Properties) {

            $Description = @($Sensor.Value)

            [PSCustomObject]@{
                DeviceId    = $DeviceId
                Sensor      = $Sensor.Name
                Name        = $Description[0]
                Unit        = if ($Description.Count -gt 1) { $Description[1] } else { $null }
            }

        }

    }

    end {}

}
