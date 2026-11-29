function Get-uRADMonitorLocalData {
<#
    .SYNOPSIS
        Gets the local data of a uRADMonitor unit

    .DESCRIPTION
        The Get-uRADMonitorLocalData cmdlet gets the json data that a uRADMonitor unit serves
        from its own web server on the local network (http://<IPAddress>/j)

        The uRADMonitor API & its credentials are not used, no authentication is required

        Example of the response of a unit:
            {"data":{"id":"110000A6","type":"1","detector":"SBM20","cpm":16,"temperature":8.50,"uptime":4240269}}

        The properties of data are returned together with the IPAddress that was used, use -Raw
        to return the response of the unit as is

    .PARAMETER IPAddress
        Defines the IP address (or the host name) of the unit

        Multiple units can be defined or passed in from the pipeline

    .PARAMETER TimeoutSec
        Defines how many seconds to wait for the unit to respond

        Default value: 10

    .PARAMETER Raw
        Returns the response of the unit as is

    .EXAMPLE
        Get-uRADMonitorLocalData -IPAddress 172.22.10.50

        Returns the local data of the unit at 172.22.10.50

    .EXAMPLE
        '172.22.10.50', '172.22.10.51' | Get-uRADMonitorLocalData

        Returns the local data of multiple units

    .EXAMPLE
        Get-uRADMonitorLocalData -IPAddress 172.22.10.50 -Raw

        Returns the response of the unit as is

    .NOTES
        Endpoint : GET http://<IPAddress>/j

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Local/Get-uRADMonitorLocalData.html
#>

    [CmdletBinding()]
    [Alias('Get-URMLocalData')]
    param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [Alias('ComputerName', 'HostName')]
        [ValidateScript({
            if ([System.Uri]::CheckHostName($_) -eq [System.UriHostNameType]::Unknown) { throw "[ $_ ] is not a valid IP address or host name" }
            $true
        })]
        [string[]]$IPAddress,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, 600)]
        [int]$TimeoutSec = 10,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName = $MyInvocation.MyCommand.Name

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        foreach ($Address in $IPAddress) {

            # An IPv6 address must be wrapped in brackets to be part of a uri
            $UriHost = if ([System.Uri]::CheckHostName($Address) -eq [System.UriHostNameType]::IPv6) { '[' + $Address.Trim('[', ']') + ']' } else { $Address }

            try {
                $Response = Invoke-uRADMonitorRequest -Method GET -LocalUri "http://$UriHost/j" -TimeoutSec $TimeoutSec
            }
            catch {
                Write-Error "Unable to get the local data of [ $Address ] - $($_.Exception.Message)"
                continue
            }

            if ($Raw) { $Response; continue }

            if (-not $Response.PSObject.Properties['data']) {
                Write-Error "The response of [ $Address ] is not valid uRADMonitor local data"
                continue
            }

            $Result = [ordered]@{ IPAddress = $Address }
            foreach ($Property in $Response.data.PSObject.Properties) { $Result[$Property.Name] = $Property.Value }

            [PSCustomObject]$Result

        }

    }

    end {}

}
