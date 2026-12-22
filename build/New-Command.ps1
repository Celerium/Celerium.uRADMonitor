<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: New-Command.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-21
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Scaffolds a new function of the Celerium.uRADMonitor module

.DESCRIPTION
    The New-Command.ps1 script scaffolds a new function (Verb-Noun) of the Celerium.uRADMonitor module

        - Creates <ModuleName>\Public\<Category>\<Verb-Noun>.ps1 (or <ModuleName>\Private\<Category>\<Verb-Noun>.ps1)
          with comment based help in the style of the other functions of the module
          (a function with a state changing verb, such as New, Set, or Remove, gets SupportsShouldProcess)
        - Does not create a test file, the tests of this repository are combined test files. The script shows where to add the tests
        - Registers the function in the source manifest (Celerium.uRADMonitor\Celerium.uRADMonitor.psd1) by running build\Update-ModuleManifestExports.ps1
          (NestedModules, FunctionsToExport, & AliasesToExport). The helper can only update the manifest of the repository that holds the script. With another -RootPath the manifest is not changed & a warning shows the helper command to run
        - Adds an alias to the function (the uRADMonitor noun is replaced with URM, such as Get-URMExample) that every function of the module has

    The name must use an approved verb (Get-Verb) & the noun must start with uRADMonitor. An existing file is never
    overwritten unless -Force is used

.PARAMETER Name
    The name of the function in the Verb-Noun format

    Example: Get-uRADMonitorExample

.PARAMETER Category
    The PascalCase name of the folder in the Public or Private folder that holds the function

    The folder is created when it does not exist

    Example: Devices

.PARAMETER Scope
    Defines if the function is a Public or a Private function (every function of both folders is exported by the module)

    Default value: Public

.PARAMETER RootPath
    The root of the repository (the folder that holds the module folder)

    Default value: the parent folder of the build folder

.PARAMETER ModuleName
    The name of the module to add the function to

    Default value: Celerium.uRADMonitor

.PARAMETER Force
    Overwrites the function file (& the test file) when they already exist

.EXAMPLE
    .\New-Command.ps1 -Name Get-uRADMonitorExample -Category Devices

    Creates the public function Get-uRADMonitorExample in the Public\Devices folder

.EXAMPLE
    .\New-Command.ps1 -Name Set-uRADMonitorExample -Category ApiCalls -Scope Private

    Creates the private function Set-uRADMonitorExample in the Private\ApiCalls folder, it supports -WhatIf because Set is a state changing verb

.EXAMPLE
    .\New-Command.ps1 -Name Get-uRADMonitorExample -Category Devices -WhatIf

    Shows what would be created without writing any files

.INPUTS
    N/A

.OUTPUTS
    PSCustomObject

    Type, Name, Action (Created, Overwritten, or Updated), & Path of every file that is written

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
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter(Mandatory = $true, Position = 1)]
        [ValidateNotNullOrEmpty()]
        [string]$Category,

        [Parameter(Mandatory = $false)]
        [ValidateSet('Public', 'Private')]
        [string]$Scope = 'Public',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$RootPath = (Split-Path -Path $PSScriptRoot -Parent),

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName = 'Celerium.uRADMonitor',

        [Parameter(Mandatory = $false)]
        [switch]$Force
    )

#EndRegion  [ Parameters ]

#Region     [ Repository Settings ]

# Everything that is different between the Celerium repositories
$Setting = @{
    NounPrefix              = 'uRADMonitor'
    # Every function also has an alias, the first value of the noun is replaced with the second value (empty when there is no alias)
    AliasNoun               = @('uRADMonitor', 'URM')
    FlatPublic              = $false
    DefaultCategory         = ''
    HelpStyle               = 'Indented'
    Author                  = 'David Schulte'
    Copyright               = 'Copyright 1990-2027 Celerium'
    Link                    = @{
        Public  = @('https://celerium.github.io/{ModuleName}/site/{Category}/{Name}.html')
        Private = @('https://celerium.github.io/{ModuleName}/site/Internal/{Name}.html')
    }
    Note                    = @{
        Public  = @('Endpoint : GET /resource')
        Private = @('N/A')
    }
    # Per function test file (relative to the tests folder), empty when the repository only has combined test files
    TestPath                = @{
        Public  = ''
        Private = ''
    }
    TestHint                = @{
        Public  = 'tests/Public/PublicFunctions.Tests.ps1'
        Private = 'tests/Private/<Category>'
    }
    ManifestStrategy        = 'Helper'
    ManifestHelper          = 'Update-ModuleManifestExports.ps1'
    ManifestHelperUsesPath  = $false
}

$StateChangingVerb = @(
    'Add', 'Approve', 'Backup', 'Block', 'Clear', 'Compress', 'Copy', 'Deny', 'Disable', 'Dismount', 'Edit', 'Enable',
    'Expand', 'Export', 'Grant', 'Import', 'Initialize', 'Install', 'Invoke', 'Lock', 'Merge', 'Mount', 'Move', 'New',
    'Publish', 'Redo', 'Register', 'Remove', 'Rename', 'Repair', 'Reset', 'Restart', 'Restore', 'Resume', 'Revoke', 'Save',
    'Send', 'Set', 'Start', 'Stop', 'Submit', 'Suspend', 'Sync', 'Unblock', 'Undo', 'Uninstall', 'Unlock', 'Unregister',
    'Unpublish', 'Update', 'Write'
)

#EndRegion  [ Repository Settings ]

#Region     [ Helper Functions ]

function Get-NewLineStyle {
    # The line ending that the existing function files use, LF when there are no files to look at
    param ([string]$ModulePath)

    $Files = @(
        foreach ($Folder in 'Public', 'Private') {
            $FolderPath = Join-Path -Path $ModulePath -ChildPath $Folder
            if (Test-Path -LiteralPath $FolderPath -PathType Container) {
                Get-ChildItem -LiteralPath $FolderPath -Filter '*.ps1' -File -Recurse -ErrorAction Stop | Select-Object -First 10
            }
        }
    )

    $CrLfCount = @($Files | Where-Object { [System.IO.File]::ReadAllText($_.FullName).Contains("`r`n") }).Count

    if ($Files.Count -gt 0 -and $CrLfCount * 2 -gt $Files.Count) { return "`r`n" }
    return "`n"
}

function Write-TextFile {
    # UTF-8 without a BOM
    param ([string]$Path, [string]$Text, [string]$NewLine)

    $Folder = Split-Path -Path $Path -Parent
    if (-not (Test-Path -LiteralPath $Folder -PathType Container)) {
        $null = New-Item -Path $Folder -ItemType Directory -Force -ErrorAction Stop
    }

    $Content = $Text.Replace("`r`n", "`n").Replace("`n", $NewLine)
    [System.IO.File]::WriteAllText($Path, $Content, [System.Text.UTF8Encoding]::new($false))
}

function Get-AliasName {
    param ([string]$Verb, [string]$Noun)

    if ($Setting.AliasNoun.Count -ne 2) { return '' }
    return "$Verb-$($Noun.Replace($Setting.AliasNoun[0], $Setting.AliasNoun[1]))"
}

function Get-FunctionContent {
    param (
        [string]$Name,
        [string]$Verb,
        [string]$Noun,
        [string]$Scope,
        [string]$LinkCategory,
        [bool]$StateChanging
    )

    $Links = foreach ($Link in $Setting.Link[$Scope]) {
        $Link.Replace('{ModuleName}', $ModuleName).Replace('{Category}', $LinkCategory).Replace('{Name}', $Name)
    }

    if ($StateChanging) {
        $Binding = '[CmdletBinding(SupportsShouldProcess)]'
        $Body = @(
            "        if (`$PSCmdlet.ShouldProcess('$Noun', '$Verb')) {"
            ''
            '            # TODO: Add the code of the function'
            ''
            '        }'
        ) -join "`n"
    }
    else {
        $Binding = '[CmdletBinding()]'
        $Body = '        # TODO: Add the code of the function'
    }

    $AliasName = Get-AliasName -Verb $Verb -Noun $Noun
    if ($AliasName) { $Binding += "`n    [Alias('$AliasName')]" }

    if ($Setting.HelpStyle -eq 'Flat') {

        $Template = @'
function {{Name}} {
<#
.NOTES
    {{Copyright}}

    NAME: {{Name}}
    Type: {{Scope}}

        AUTHOR:  {{Author}}
        DATE:    {{Date}}
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    TODO: Describe what {{Name}} does in one line

.DESCRIPTION
    The {{Name}} function TODO: describe what the function does

.EXAMPLE
    {{Name}}

    TODO: Describe what this example does

.INPUTS
    N/A

.OUTPUTS
    N/A

{{Links}}
#>

    {{Binding}}
    param ()

    begin {

        $FunctionName = $MyInvocation.MyCommand.Name

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

{{Body}}

    }

    end {}

}

'@

        $LinkText = (@($Links | ForEach-Object { ".LINK`n    $_" })) -join "`n`n"
        $Notes = ''
    }
    else {

        $Template = @'
function {{Name}} {
<#
    .SYNOPSIS
        TODO: Describe what {{Name}} does in one line

    .DESCRIPTION
        The {{Name}} cmdlet TODO: describe what the cmdlet does

    .EXAMPLE
        {{Name}}

        TODO: Describe what this example does

    .NOTES
{{Notes}}

{{Links}}
#>

    {{Binding}}
    param ()

    begin {

        $FunctionName = $MyInvocation.MyCommand.Name

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

{{Body}}

    }

    end {}

}

'@

        $LinkText = (@($Links | ForEach-Object { "    .LINK`n        $_" })) -join "`n`n"
        $Notes = (@($Setting.Note[$Scope] | ForEach-Object { "        $_" })) -join "`n"
    }

    $Content = $Template.Replace("`r`n", "`n")
    $Content = $Content.Replace('{{Links}}', $LinkText).Replace('{{Notes}}', $Notes)
    $Content = $Content.Replace('{{Binding}}', $Binding).Replace('{{Body}}', $Body)
    $Content = $Content.Replace('{{Copyright}}', $Setting.Copyright).Replace('{{Author}}', $Setting.Author)
    $Content = $Content.Replace('{{Date}}', (Get-Date -Format 'yyyy-MM-dd')).Replace('{{Scope}}', $Scope)
    $Content = $Content.Replace('{{Verb}}', $Verb).Replace('{{Noun}}', $Noun).Replace('{{Name}}', $Name)

    return $Content
}

function Get-TestContent {
    param ([string]$Name)

    $Template = @'
<#
.NOTES
    {{Copyright}}

    NAME: {{Name}}.Tests.ps1
    Type: PowerShell

        AUTHOR:  {{Author}}
        DATE:    {{Date}}
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the {{Name}} function

.DESCRIPTION
    Pester tests for the {{Name}} function

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

    Default value: the version of the source module manifest

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    Invoke-Pester -Path .\{{Name}}.Tests.ps1 -Output Detailed

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = '{{ModuleName}}',

    [Parameter(Mandatory = $false)]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [ValidateSet('built', 'notBuilt')]
    [string]$BuildTarget = 'notBuilt'
)

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    if (-not $Version) {
        $ManifestPath = Join-Path -Path (Join-Path -Path (Get-TestRootPath) -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1"
        $Version = (Import-PowerShellDataFile -Path $ManifestPath).ModuleVersion
    }

    Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the [ {{Name}} ] function with [ $PesterTestName ]" {

    It "Is available in the module" {
        (Get-Command -Name '{{Name}}' -Module $ModuleName).Name | Should -Be '{{Name}}'
    }

}

'@

    $Content = $Template.Replace("`r`n", "`n")
    $Content = $Content.Replace('{{Copyright}}', $Setting.Copyright).Replace('{{Author}}', $Setting.Author)
    $Content = $Content.Replace('{{Date}}', (Get-Date -Format 'yyyy-MM-dd')).Replace('{{ModuleName}}', $ModuleName)
    $Content = $Content.Replace('{{Name}}', $Name)

    return $Content
}

function Add-ManifestEntry {
    # Adds a value to a multi line array of the manifest text, the rest of the text is not changed
    # Success is false when the array has a format that can not be edited safely
    param ([string]$Text, [string]$Key, [string]$Value)

    $Result = [PSCustomObject]@{ Success = $false; Changed = $false; Text = $Text }

    $Pattern = '(?m)^(?<Head>[ \t]*' + $Key + '[ \t]*=[ \t]*@\([ \t]*\r?\n)(?<Body>(?:[^\r\n)]*\r?\n)*?)(?<Tail>[ \t]*\))'
    $Block = [regex]::Match($Text, $Pattern)
    if (-not $Block.Success) { return $Result }

    $Body = $Block.Groups['Body']
    $Entries = [System.Collections.Generic.List[object]]::new()

    foreach ($Line in [regex]::Matches($Body.Value, '[^\r\n]*\r?\n')) {
        $Item = [regex]::Match($Line.Value, '^(?<Indent>[ \t]*)(?<Quote>[''"])(?<Value>.*)\k<Quote>[ \t]*(?<Comma>,?)[ \t]*(?<Eol>\r?\n)$')
        if (-not $Item.Success) { return $Result }
        $Entries.Add($Item)
    }

    if ($Entries.Count -eq 0) { return $Result }

    $Result.Success = $true
    $Values = @($Entries | ForEach-Object { $_.Groups['Value'].Value })

    if (@($Values | Where-Object { $_ -eq $Value }).Count -gt 0) { return $Result }

    # The new value is placed in the order of the existing values, or at the end when they are not sorted
    $Comparer = $null
    foreach ($Candidate in [System.StringComparer]::Ordinal, [System.StringComparer]::OrdinalIgnoreCase) {
        $IsSorted = $true
        for ($Index = 1; $Index -lt $Values.Count; $Index++) {
            if ($Candidate.Compare($Values[$Index - 1], $Values[$Index]) -gt 0) { $IsSorted = $false; break }
        }
        if ($IsSorted) { $Comparer = $Candidate; break }
    }

    $Position = $Values.Count
    if ($Comparer) {
        for ($Index = 0; $Index -lt $Values.Count; $Index++) {
            if ($Comparer.Compare($Values[$Index], $Value) -gt 0) { $Position = $Index; break }
        }
    }

    $Reference = $Entries[[Math]::Min($Position, $Entries.Count - 1)]
    $Lines = [System.Collections.Generic.List[string]]::new()
    foreach ($Entry in $Entries) { $Lines.Add($Entry.Value) }

    $NewComma = ','
    if ($Position -ge $Entries.Count -and $Entries[$Entries.Count - 1].Groups['Comma'].Value -ne ',') {
        $Lines[$Lines.Count - 1] = [regex]::Replace($Lines[$Lines.Count - 1], '[ \t]*(\r?\n)$', ',$1')
        $NewComma = ''
    }

    $Quote = $Reference.Groups['Quote'].Value
    $Lines.Insert($Position, $Reference.Groups['Indent'].Value + $Quote + $Value + $Quote + $NewComma + $Reference.Groups['Eol'].Value)

    $Result.Changed = $true
    $Result.Text = $Text.Substring(0, $Body.Index) + ($Lines -join '') + $Text.Substring($Body.Index + $Body.Length)

    return $Result
}

function Register-ManifestFunction {
    # Registers the function in the source manifest with text edits. Returns $true when the manifest was changed
    param ([string]$ManifestPath, [string]$FunctionName, [string]$NestedModule, [string]$AliasName)

    $Bytes      = [System.IO.File]::ReadAllBytes($ManifestPath)
    $HasBom     = $Bytes.Length -ge 3 -and $Bytes[0] -eq 0xEF -and $Bytes[1] -eq 0xBB -and $Bytes[2] -eq 0xBF
    $Offset     = if ($HasBom) { 3 } else { 0 }
    $Encoding   = [System.Text.UTF8Encoding]::new($false)
    $Text       = $Encoding.GetString($Bytes, $Offset, $Bytes.Length - $Offset)
    $NewText    = $Text

    $Nested = Add-ManifestEntry -Text $NewText -Key 'NestedModules' -Value $NestedModule
    if ($Nested.Success) { $NewText = $Nested.Text }
    elseif ([regex]::IsMatch($NewText, '(?m)^[ \t]*NestedModules[ \t]*=')) {
        Write-Warning "The NestedModules entry of [ $ManifestPath ] can not be edited safely. Add this line to NestedModules: '$NestedModule',"
    }
    else { Write-Verbose "The manifest has no NestedModules entry, [ $NestedModule ] is not added" }

    $Exports = Add-ManifestEntry -Text $NewText -Key 'FunctionsToExport' -Value $FunctionName
    if ($Exports.Success) { $NewText = $Exports.Text }
    else { Write-Warning "The FunctionsToExport entry of [ $ManifestPath ] can not be edited safely. Add this line to FunctionsToExport: '$FunctionName'," }

    $Aliases = $null
    if ($AliasName) {
        $Aliases = Add-ManifestEntry -Text $NewText -Key 'AliasesToExport' -Value $AliasName
        if ($Aliases.Success) { $NewText = $Aliases.Text }
        else { Write-Warning "The AliasesToExport entry of [ $ManifestPath ] can not be edited safely. Add this line to AliasesToExport: '$AliasName'," }
    }

    if ($NewText -ceq $Text) { return $false }

    $NewBytes = @(if ($HasBom) { [byte[]](0xEF, 0xBB, 0xBF) }) + @($Encoding.GetBytes($NewText))
    [System.IO.File]::WriteAllBytes($ManifestPath, [byte[]]$NewBytes)

    try {
        $Manifest = Import-PowerShellDataFile -Path $ManifestPath -ErrorAction Stop
        if ($Exports.Success -and $Manifest.FunctionsToExport -notcontains $FunctionName) { throw "[ $FunctionName ] is not in FunctionsToExport" }
        if ($Aliases -and $Aliases.Success -and $Manifest.AliasesToExport -notcontains $AliasName) { throw "[ $AliasName ] is not in AliasesToExport" }
    }
    catch {
        [System.IO.File]::WriteAllBytes($ManifestPath, $Bytes)
        Write-Warning "The edited manifest [ $ManifestPath ] is not valid ($($_.Exception.Message)), the original manifest was restored. Add [ $FunctionName ] to the manifest manually"
        return $false
    }

    return $true
}

function Invoke-ManifestHelper {
    # Runs the helper script of the repository in its own process, the helpers use exit
    param ([string]$HelperPath, [string]$ModulePath)

    $HostName = 'powershell.exe'
    if ($PSVersionTable.PSEdition -eq 'Core') { $HostName = if ($IsWindows) { 'pwsh.exe' } else { 'pwsh' } }

    $Arguments = @('-NoProfile', '-File', $HelperPath, '-ModuleName', $ModuleName)
    if ($Setting.ManifestHelperUsesPath) { $Arguments += @('-ModulePath', $ModulePath) }

    $ErrorActionPreference = 'Continue'
    $Output = & (Join-Path -Path $PSHOME -ChildPath $HostName) @Arguments 2>&1
    $ExitCode = $LASTEXITCODE

    foreach ($Line in $Output) { Write-Verbose "[ $($Setting.ManifestHelper) ] $Line" }

    if ($ExitCode -ne 0) { throw "$($Setting.ManifestHelper) failed with exit code [ $ExitCode ]: $($Output -join ' ')" }
}

#EndRegion  [ Helper Functions ]

#Region     [ Validation ]

$NameMatch = [regex]::Match($Name, '^(?<Verb>[A-Za-z]+)-(?<Noun>[A-Za-z][A-Za-z0-9]*)$')
if (-not $NameMatch.Success) {
    throw "The name [ $Name ] is not valid, use the Verb-Noun format such as [ Get-$($Setting.NounPrefix)Example ]"
}

$Verb = $NameMatch.Groups['Verb'].Value
$Noun = $NameMatch.Groups['Noun'].Value

$ApprovedVerb = @(Get-Verb | ForEach-Object { $_.Verb } | Where-Object { $_ -eq $Verb })
if ($ApprovedVerb.Count -eq 0) {
    throw "The verb [ $Verb ] of [ $Name ] is not an approved PowerShell verb, run Get-Verb to list the approved verbs"
}
if ($ApprovedVerb[0] -cne $Verb) {
    throw "The verb [ $Verb ] of [ $Name ] must be written as [ $($ApprovedVerb[0]) ]"
}

if (-not $Noun.StartsWith($Setting.NounPrefix, [System.StringComparison]::Ordinal)) {
    throw "The noun [ $Noun ] of [ $Name ] must start with [ $($Setting.NounPrefix) ], such as [ $Verb-$($Setting.NounPrefix)Example ]"
}
if (-not [regex]::IsMatch($Noun.Substring($Setting.NounPrefix.Length), '^([A-Z0-9][A-Za-z0-9]*)?$')) {
    throw "The noun [ $Noun ] of [ $Name ] must be PascalCase, such as [ $Verb-$($Setting.NounPrefix)Example ]"
}

if ($Category) {
    if ($Category -match '[\\/:]|\.\.') {
        throw "The category [ $Category ] can not contain path separators or '..'"
    }
    if ($Category -cnotmatch '^[A-Z][A-Za-z0-9]*$') {
        throw "The category [ $Category ] must be PascalCase, such as [ Example ]"
    }
}

$UsesCategoryFolder = -not ($Scope -eq 'Public' -and $Setting.FlatPublic)
if ($UsesCategoryFolder -and -not $Category) {
    throw "A category is required to create a $Scope function, such as -Category Example"
}

#EndRegion  [ Validation ]

#Region     [ Paths ]

$RootFullPath   = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($RootPath).TrimEnd('\', '/')
$ModulePath     = Join-Path -Path $RootFullPath -ChildPath $ModuleName
$ManifestPath   = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"

if (-not (Test-Path -LiteralPath $ManifestPath -PathType Leaf)) {
    throw "The module manifest [ $ManifestPath ] was not found, check the -RootPath & -ModuleName parameters"
}

$FolderPath     = Join-Path -Path $ModulePath -ChildPath $Scope
$NestedModule   = "$Scope/$Name.ps1"
if ($UsesCategoryFolder) {
    $FolderPath     = Join-Path -Path $FolderPath -ChildPath $Category
    $NestedModule   = "$Scope/$Category/$Name.ps1"
}
$FunctionPath = Join-Path -Path $FolderPath -ChildPath "$Name.ps1"

foreach ($Folder in 'Public', 'Private') {
    $SearchPath = Join-Path -Path $ModulePath -ChildPath $Folder
    if (-not (Test-Path -LiteralPath $SearchPath -PathType Container)) { continue }

    $Existing = @(Get-ChildItem -LiteralPath $SearchPath -Filter "$Name.ps1" -File -Recurse -ErrorAction Stop | Where-Object { $_.FullName -ne $FunctionPath })
    if ($Existing.Count -gt 0) {
        throw "The function [ $Name ] already exists in [ $($Existing[0].FullName) ]"
    }
}

if ((Test-Path -LiteralPath $FunctionPath -PathType Leaf) -and -not $Force) {
    throw "The file [ $FunctionPath ] already exists, use -Force to overwrite it"
}

$TestPattern = $Setting.TestPath[$Scope]
$TestFilePath = $null
if ($TestPattern) {
    $TestRelativePath = $TestPattern.Replace('{Category}', $Category).Replace('{Name}', $Name).Replace('/', [System.IO.Path]::DirectorySeparatorChar)
    $TestFilePath = Join-Path -Path (Join-Path -Path $RootFullPath -ChildPath 'tests') -ChildPath $TestRelativePath
}

#EndRegion  [ Paths ]

#Region     [ Main Code ]

$StateChanging  = $StateChangingVerb -contains $Verb
$LinkCategory   = if ($Category) { $Category } else { $Setting.DefaultCategory }
$NewLine        = Get-NewLineStyle -ModulePath $ModulePath
$Results        = [System.Collections.Generic.List[object]]::new()

# Function file
$FunctionAction = 'Created'
$FunctionVerb   = 'Create'
if (Test-Path -LiteralPath $FunctionPath -PathType Leaf) { $FunctionAction = 'Overwritten'; $FunctionVerb = 'Overwrite' }

if ($PSCmdlet.ShouldProcess($FunctionPath, "$FunctionVerb the $Scope function [ $Name ]")) {

    $FunctionContent = Get-FunctionContent -Name $Name -Verb $Verb -Noun $Noun -Scope $Scope -LinkCategory $LinkCategory -StateChanging $StateChanging
    Write-TextFile -Path $FunctionPath -Text $FunctionContent -NewLine $NewLine

    $Results.Add([PSCustomObject]@{ Type = 'Function'; Name = $Name; Action = $FunctionAction; Path = $FunctionPath })

}

# Test file
if ($TestFilePath) {

    $TestExists = Test-Path -LiteralPath $TestFilePath -PathType Leaf

    if ($TestExists -and -not $Force) {
        Write-Warning "The test file [ $TestFilePath ] already exists and is not changed, use -Force to overwrite it"
    }
    else {
        $TestAction = 'Created'
        $TestVerb   = 'Create'
        if ($TestExists) { $TestAction = 'Overwritten'; $TestVerb = 'Overwrite' }

        if ($PSCmdlet.ShouldProcess($TestFilePath, "$TestVerb the Pester test file of [ $Name ]")) {
            Write-TextFile -Path $TestFilePath -Text (Get-TestContent -Name $Name) -NewLine $NewLine
            $Results.Add([PSCustomObject]@{ Type = 'Test'; Name = $Name; Action = $TestAction; Path = $TestFilePath })
        }
    }

}
else {
    Write-Information -MessageData "This repository has no test file per function, add the tests of [ $Name ] to [ $($Setting.TestHint[$Scope]) ]" -InformationAction Continue
}

# Module manifest
if ($Setting.ManifestStrategy -eq 'Helper') {

    $HelperPath     = Join-Path -Path $PSScriptRoot -ChildPath $Setting.ManifestHelper
    $RepositoryPath = (Split-Path -Path $PSScriptRoot -Parent).TrimEnd('\', '/')
    $HelperCommand  = "./build/$($Setting.ManifestHelper) -ModuleName $ModuleName"
    $CanTargetRoot  = $Setting.ManifestHelperUsesPath -or [string]::Equals($RootFullPath, $RepositoryPath, [System.StringComparison]::OrdinalIgnoreCase)

    if ($PSCmdlet.ShouldProcess($ManifestPath, "Update the module manifest with $($Setting.ManifestHelper)")) {

        if (-not $CanTargetRoot) {
            Write-Warning "$($Setting.ManifestHelper) can only update the manifest of the repository that holds the script, the manifest of [ $RootFullPath ] is not changed. Run: $HelperCommand"
        }
        elseif (-not (Test-Path -LiteralPath $HelperPath -PathType Leaf)) {
            Write-Warning "The script [ $HelperPath ] was not found, the manifest is not changed. Add [ $Name ] to the manifest manually"
        }
        else {
            try {
                Invoke-ManifestHelper -HelperPath $HelperPath -ModulePath $ModulePath
                $Results.Add([PSCustomObject]@{ Type = 'Manifest'; Name = $Name; Action = 'Updated'; Path = $ManifestPath })
            }
            catch {
                Write-Warning "$($_.Exception.Message) Check the manifest & run: $HelperCommand"
            }
        }

    }

}
else {

    if ($PSCmdlet.ShouldProcess($ManifestPath, "Add [ $Name ] to the module manifest")) {
        if (Register-ManifestFunction -ManifestPath $ManifestPath -FunctionName $Name -NestedModule $NestedModule -AliasName (Get-AliasName -Verb $Verb -Noun $Noun)) {
            $Results.Add([PSCustomObject]@{ Type = 'Manifest'; Name = $Name; Action = 'Updated'; Path = $ManifestPath })
        }
    }

}

$Results

#EndRegion  [ Main Code ]
