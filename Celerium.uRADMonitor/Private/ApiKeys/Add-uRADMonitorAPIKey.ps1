function Add-uRADMonitorAPIKey {
<#
    .SYNOPSIS
        Sets your user ID & user key used to authenticate API calls

    .DESCRIPTION
        The Add-uRADMonitorAPIKey cmdlet sets the user ID & user key which are used to
        authenticate API calls made to uRADMonitor

        uRADMonitor authenticates a call with the X-User-id & X-User-hash HTTP headers
        Both values are displayed in the API tab of the uRADMonitor dashboard:
            https://www.uradmonitor.com/dashboard

        The user key is stored in memory as a SecureString, treat it like a password

    .PARAMETER UserId
        Defines the uRADMonitor user ID (sent as the X-User-id header)

    .PARAMETER ApiKey
        Plain text user key (sent as the X-User-hash header)

        If not defined the cmdlet will prompt you to enter the user key which
        will be stored as a SecureString

    .PARAMETER ApiKeySecureString
        Input a SecureString object containing the user key

    .EXAMPLE
        Add-uRADMonitorAPIKey -UserId 12345

        Prompts to enter in the user key which will be stored as a SecureString

    .EXAMPLE
        Add-uRADMonitorAPIKey -UserId 12345 -ApiKey 'a1b2c3d4'

        Converts the string to a SecureString and stores it in the global variable

    .EXAMPLE
        'a1b2c3d4' | Add-uRADMonitorAPIKey -UserId 12345

        The user key is passed in from the pipeline

    .EXAMPLE
        Add-uRADMonitorAPIKey -UserId 12345 -ApiKeySecureString (Read-Host -AsSecureString)

        Stores an existing SecureString object

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.uRADMonitor/site/Internal/Add-uRADMonitorAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'AsPlainText')]
    [Alias('Set-uRADMonitorAPIKey', 'Add-URMAPIKey', 'Set-URMAPIKey')]
    Param (
        [Parameter(Mandatory = $true)]
        [ValidatePattern('^\d+$')]
        [string]$UserId,

        [Parameter(Mandatory = $false, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [AllowEmptyString()]
        [string]$ApiKey,

        [Parameter(Mandatory = $true, ParameterSetName = 'AsSecureString')]
        [ValidateNotNullOrEmpty()]
        [securestring]$ApiKeySecureString
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText'       {
                if ($ApiKey) {
                    $SecureString = ConvertTo-SecureString $ApiKey -AsPlainText -Force
                }
                else {
                    $SecureString = Read-Host -Prompt 'Please enter your user key' -AsSecureString
                }
            }

            'AsSecureString'    { $SecureString = $ApiKeySecureString }

        }

        Set-Variable -Name 'uRADMonitorModuleUserId'        -Value $UserId       -Option ReadOnly -Scope Global -Force
        Set-Variable -Name 'uRADMonitorModuleApiSecretKey'  -Value $SecureString -Option ReadOnly -Scope Global -Force

    }

    end {}

}
