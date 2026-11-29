<#
.NOTES
    Copyright 1990-2026 Celerium

    NAME: Update-ModuleManifestExports.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-15
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Keeps the NestedModules, FunctionsToExport, & AliasesToExport of the module manifest in sync with the source files

.DESCRIPTION
    The Update-ModuleManifestExports.ps1 script reads every .ps1 file in the Private & Public folders
    of the module and updates the following entries of the module manifest:

        - NestedModules     Every file, private files first. This is the load order of the source module
        - FunctionsToExport Every function that is defined in the files (private & public)
        - AliasesToExport   Every alias that is defined with the [Alias()] attribute of the functions

    Every function is exposed when the module is imported, nothing is exported with a wildcard

    Use -Check in a pipeline to fail when the manifest is not up to date

.PARAMETER ModuleName
    The name of the module to update

    Default value: Celerium.uRADMonitor

.PARAMETER Check
    Does not write the manifest, exits with an error when the manifest is not up to date

.EXAMPLE
    .\Update-ModuleManifestExports.ps1

    Updates the entries of the module manifest

.EXAMPLE
    .\Update-ModuleManifestExports.ps1 -Check

    Fails when the entries of the module manifest are not up to date

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 5.1

#Region     [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName = 'Celerium.uRADMonitor',

        [Parameter(Mandatory = $false)]
        [switch]$Check
    )

#EndRegion  [ Parameters ]

try {

    $RootPath       = Split-Path -Path $PSScriptRoot -Parent
    $ModulePath     = Join-Path -Path $RootPath -ChildPath $ModuleName
    $ManifestPath   = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

    $Files = foreach ($Folder in 'Private', 'Public') {
        Get-ChildItem -Path (Join-Path -Path $ModulePath -ChildPath $Folder) -Filter '*.ps1' -Recurse -File
    }

    # Private files are loaded first, ordinal sorting gives the same load order on every operating system
    $Paths  = [string[]]@($Files | ForEach-Object { $_.FullName.Substring($ModulePath.Length + 1).Replace('\', '/') })
    $Keys   = [string[]]@($Paths | ForEach-Object { $(if ($_.StartsWith('Private/')) { '0' } else { '1' }) + $_.ToLowerInvariant() })
    [Array]::Sort($Keys, $Paths, [System.StringComparer]::Ordinal)

    $Functions  = [System.Collections.Generic.List[string]]::new()
    $Aliases    = [System.Collections.Generic.List[string]]::new()

    foreach ($Path in $Paths) {

        $Ast = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path -Path $ModulePath -ChildPath $Path), [ref]$null, [ref]$null)

        foreach ($Function in $Ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] }) {

            $Functions.Add($Function.Name)

            $AliasAttributes = @($Function.Body.ParamBlock.Attributes | Where-Object { $_.TypeName.Name -eq 'Alias' })
            foreach ($Attribute in $AliasAttributes) {
                foreach ($Argument in $Attribute.PositionalArguments) { $Aliases.Add([string]$Argument.Value) }
            }

        }

    }

    $Duplicates = @($Functions + $Aliases | Group-Object | Where-Object { $_.Count -gt 1 })
    if ($Duplicates) { throw "Duplicate function or alias names found - $($Duplicates.Name -join ', ')" }

    $Content    = [System.IO.File]::ReadAllText($ManifestPath)
    $NewLine    = if ($Content.Contains("`r`n")) { "`r`n" } else { "`n" }

    $Updates = @(
        @{ Key = 'NestedModules';       Indent = 20; Values = @($Paths) }
        @{ Key = 'FunctionsToExport';   Indent = 8;  Values = @($Functions) }
        @{ Key = 'AliasesToExport';     Indent = 8;  Values = @($Aliases) }
    )

    $NewContent = $Content
    foreach ($Update in $Updates) {

        $Lines  = $Update.Values | ForEach-Object { (' ' * $Update.Indent) + "'$_'" }
        $Block  = '${1}' + $NewLine + ($Lines -join (',' + $NewLine)) + $NewLine + '${2}'
        $Regex  = "(?ms)(^[ \t]*$($Update.Key)\s*=\s*@\().*?(^[ \t]*\))"

        if (-not [regex]::IsMatch($NewContent, $Regex)) { throw "The [ $($Update.Key) ] entry was not found in [ $ManifestPath ]" }
        $NewContent = [regex]::new($Regex).Replace($NewContent, $Block, 1)

    }

    if ($NewContent -eq $Content) {
        Write-Verbose "The manifest [ $ManifestPath ] is up to date"
        return
    }

    if ($Check) {
        Write-Error "The manifest [ $ManifestPath ] is not up to date, run ./build/Update-ModuleManifestExports.ps1 and commit the changes"
        exit 1
    }

    if ($PSCmdlet.ShouldProcess($ManifestPath, 'Update the NestedModules, FunctionsToExport, & AliasesToExport')) {
        [System.IO.File]::WriteAllText($ManifestPath, $NewContent, [System.Text.UTF8Encoding]::new($false))
        Write-Verbose "Updated [ $ManifestPath ] with [ $($Functions.Count) ] functions & [ $($Aliases.Count) ] aliases"
    }

}
catch {
    Write-Error $_
    exit 1
}
