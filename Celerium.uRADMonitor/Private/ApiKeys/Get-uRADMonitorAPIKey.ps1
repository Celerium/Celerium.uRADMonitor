function Get-uRADMonitorAPIKey {
<#
    .SYNOPSIS
        Gets the uRADMonitor user key or user ID

    .DESCRIPTION
        The Get-uRADMonitorAPIKey cmdlet gets the uRADMonitor user key (or user ID)
        from the global variables

        By default the user key is returned as a SecureString

    .PARAMETER AsPlainText
        Decrypt and return the user key in plain text

    .PARAMETER UserId
        Returns the user ID instead of the user key

    .EXAMPLE
        Get-uRADMonitorAPIKey

        Gets the user key and returns it as a SecureString

    .EXAMPLE
        Get-uRADMonitorAPIKey -AsPlainText

        Gets the user key and returns it as plain text

    .EXAMPLE
        Get-uRADMonitorAPIKey -UserId

        Returns the user ID that is stored with Add-uRADMonitorAPIKey

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Get-uRADMonitorAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [Alias('Get-URMAPIKey')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText,

        [Parameter(Mandatory = $false)]
        [switch]$UserId
    )

    begin {}

    process {

        try {

            if ($uRADMonitorModuleApiSecretKey) {

                if ($UserId) { return $uRADMonitorModuleUserId }

                if ($AsPlainText) {
                    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($uRADMonitorModuleApiSecretKey)
                    [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($BSTR)
                }
                else { $uRADMonitorModuleApiSecretKey }

            }
            else { Write-Warning "The uRADMonitor user key is not set. Run Add-uRADMonitorAPIKey to set the user ID & user key" }

        }
        catch {
            Write-Error $_
        }
        finally {
            if ($BSTR) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR) }
        }

    }

    end {}

}
