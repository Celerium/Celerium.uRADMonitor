<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: New-Command.Tests.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-12-21
        EMAIL:   celerium@Celerium.org

.SYNOPSIS
    Pester tests for the build\New-Command.ps1 script

.DESCRIPTION
    Pester tests for the build\New-Command.ps1 script

    The script & build\Update-ModuleManifestExports.ps1 are copied to a minimal repository in the TestDrive
    (the source manifest of the module is copied as well), so the files of the repository are never changed.
    No network access is needed

.PARAMETER ModuleName
    The name of the local module

    Default value: Celerium.uRADMonitor

.PARAMETER Version
    The version of the local module (not used, accepted so that every test file can be run with the same parameters)

.PARAMETER BuildTarget
    Which version of the module to run tests against (not used)

.EXAMPLE
    Invoke-Pester -Path .\tests\Build\New-Command.Tests.ps1 -Output Detailed

    Runs the tests & shows detailed results

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseDeclaredVarsMoreThanAssignments', '', Justification = 'Pester shares the variables of BeforeAll & BeforeEach with the tests')]
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '', Justification = 'Accepted so that every test file can be run with the same parameters')]
[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.uRADMonitor',

    [Parameter(Mandatory = $false)]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [string]$BuildTarget
)

BeforeDiscovery {

    $PesterTestName = (Get-Item -Path $PSCommandPath).Name

    $NounPrefix = 'uRADMonitor'

    $StateChangingCase  = foreach ($Verb in 'New', 'Set', 'Remove', 'Add', 'Update', 'Invoke', 'Install', 'Export') { @{ Name = "$Verb-$($NounPrefix)Example" } }
    $ReadOnlyCase       = foreach ($Verb in 'Get', 'Test', 'Find', 'Show') { @{ Name = "$Verb-$($NounPrefix)Example" } }

}

BeforeAll {

    $RepoPath = $PSScriptRoot
    while ($RepoPath -and -not (Test-Path -Path (Join-Path -Path (Join-Path -Path $RepoPath -ChildPath 'build') -ChildPath 'New-Command.ps1'))) { $RepoPath = Split-Path -Path $RepoPath -Parent }

    $NounPrefix     = 'uRADMonitor'
    $GetName        = "Get-$($NounPrefix)Example"
    $SetName        = "Set-$($NounPrefix)Example"
    $PrivateName    = "Get-$($NounPrefix)Helper"
    $Category       = 'Example'
    $AliasExample   = 'Get-URMExample'
    $HelperName     = 'Update-ModuleManifestExports.ps1'
    $LinkPublic     = @('https://celerium.github.io/{ModuleName}/site/{Category}/{Name}.html')
    $LinkPrivate    = @('https://celerium.github.io/{ModuleName}/site/Internal/{Name}.html')
    $TestPathPublic     = ''
    $TestPathPrivate    = ''
    $TestHintPublic     = 'tests/Public/PublicFunctions.Tests.ps1'
    $TestHintPrivate    = 'tests/Private/<Category>'

    $PublicSegment      = @('Public', $Category)
    $PublicParameter    = @{ Category = $Category }
    $LinkCategory       = $Category

    function Initialize-TestRepository {
        # A minimal repository with a copy of the script & its manifest helper script, the source manifest, & the root module file of the module
        $Root       = Join-Path -Path $TestDrive -ChildPath ([guid]::NewGuid().ToString('N'))
        $BuildPath  = Join-Path -Path $Root -ChildPath 'build'
        $ModulePath = Join-Path -Path $Root -ChildPath $ModuleName

        foreach ($Path in $BuildPath, (Join-Path -Path $ModulePath -ChildPath 'Public'), (Join-Path -Path $ModulePath -ChildPath 'Private')) {
            $null = New-Item -Path $Path -ItemType Directory -Force
        }

        $SourceBuildPath = Join-Path -Path $RepoPath -ChildPath 'build'
        Copy-Item -Path (Join-Path -Path $SourceBuildPath -ChildPath 'New-Command.ps1') -Destination $BuildPath
        Copy-Item -Path (Join-Path -Path $SourceBuildPath -ChildPath $HelperName) -Destination $BuildPath
        Copy-Item -Path (Join-Path -Path (Join-Path -Path $RepoPath -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1") -Destination $ModulePath
        Copy-Item -Path (Join-Path -Path (Join-Path -Path $RepoPath -ChildPath $ModuleName) -ChildPath "$ModuleName.psm1") -Destination $ModulePath

        return $Root
    }

    function Get-TestPath {
        param ([string]$Root, [string[]]$Segment)
        return [System.IO.Path]::Combine([string[]](@($Root, $ModuleName) + $Segment))
    }

    function Get-FunctionInfo {
        param ([string]$Path)

        $ParseErrors    = $null
        $Ast            = [System.Management.Automation.Language.Parser]::ParseFile($Path, [ref]$null, [ref]$ParseErrors)
        $Function       = @($Ast.FindAll({ $args[0] -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true))

        [PSCustomObject]@{
            ParseError  = @($ParseErrors)
            Function    = $Function
            Binding     = @($Function[0].Body.ParamBlock.Attributes | Where-Object { $_.TypeName.Name -eq 'CmdletBinding' } | ForEach-Object { $_.NamedArguments.ArgumentName })
            Help        = $Function[0].GetHelpContent()
        }
    }

    function Get-ExpectedLink {
        param ([string[]]$Pattern, [string]$Name, [string]$CategoryName)
        return @($Pattern | ForEach-Object { $_.Replace('{ModuleName}', $ModuleName).Replace('{Category}', $CategoryName).Replace('{Name}', $Name) })
    }

}

Describe "Testing the [ New-Command ] script with [ $PesterTestName ]" -Tag @('build') {

    BeforeEach {
        # The message that tells where to add the tests is checked & not shown
        Mock Write-Information {}

        $Root           = Initialize-TestRepository
        $NewCommand     = Join-Path -Path (Join-Path -Path $Root -ChildPath 'build') -ChildPath 'New-Command.ps1'
        $ManifestPath   = Join-Path -Path (Join-Path -Path $Root -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1"
        $FunctionPath   = Get-TestPath -Root $Root -Segment ($PublicSegment + "$GetName.ps1")
    }

    Context "Function file" {

        It "Creates the function file in the module folder & returns it" {
            $Result = @(& $NewCommand -Name $GetName @PublicParameter)

            $FunctionPath | Should -Exist
            @($Result | Where-Object { $_.Type -eq 'Function' }).Count | Should -Be 1
            $Result[0].Path | Should -Be $FunctionPath
            $Result[0].Name | Should -Be $GetName
            $Result[0].Action | Should -Be 'Created'
        }

        It "Writes a function that parses without errors" {
            $null = & $NewCommand -Name $GetName @PublicParameter

            $Info = Get-FunctionInfo -Path $FunctionPath
            $Info.ParseError.Count | Should -Be 0
            $Info.Function.Count | Should -Be 1
            $Info.Function[0].Name | Should -Be $GetName
        }

        It "Writes the comment based help of a public function" {
            $null = & $NewCommand -Name $GetName @PublicParameter

            $Help = (Get-FunctionInfo -Path $FunctionPath).Help
            $Help.Synopsis.Trim() | Should -Be "TODO: Describe what $GetName does in one line"
            $Help.Description | Should -BeLike "*$GetName*"
            @($Help.Examples).Count | Should -Be 1
            $Help.Notes | Should -Not -BeNullOrEmpty
            (@($Help.Links) -join '|') | Should -Be ((Get-ExpectedLink -Pattern $LinkPublic -Name $GetName -CategoryName $LinkCategory) -join '|')
        }

        It "Writes the begin, process, & end blocks" {
            $null = & $NewCommand -Name $GetName @PublicParameter

            $Text = [System.IO.File]::ReadAllText($FunctionPath)
            $Text | Should -Match '(?m)^\s+begin \{'
            $Text | Should -Match '(?m)^\s+process \{'
            $Text | Should -Match '(?m)^\s+end \{\}'
            $Text | Should -Match '(?m)^\s+\[CmdletBinding\('
        }

        It "Adds the alias of the function" {
            $null = & $NewCommand -Name $GetName @PublicParameter

            $Attribute = @((Get-FunctionInfo -Path $FunctionPath).Function[0].Body.ParamBlock.Attributes | Where-Object { $_.TypeName.Name -eq 'Alias' })
            $Attribute.Count | Should -Be 1
            $Attribute[0].PositionalArguments[0].Value | Should -Be 'Get-URMExample'
        }

        It "Creates a private function with the help link of an internal function" {
            $PrivatePath = Get-TestPath -Root $Root -Segment @('Private', $Category, "$PrivateName.ps1")

            $Result = @(& $NewCommand -Name $PrivateName -Category $Category -Scope Private)

            $PrivatePath | Should -Exist
            $Result[0].Path | Should -Be $PrivatePath

            $Info = Get-FunctionInfo -Path $PrivatePath
            $Info.ParseError.Count | Should -Be 0
            $Info.Function[0].Name | Should -Be $PrivateName
            (@($Info.Help.Links) -join '|') | Should -Be ((Get-ExpectedLink -Pattern $LinkPrivate -Name $PrivateName -CategoryName $Category) -join '|')
        }

        It "Writes the file without a BOM & with LF line endings when the module has no other files" {
            $null = & $NewCommand -Name $GetName @PublicParameter

            $Bytes = [System.IO.File]::ReadAllBytes($FunctionPath)
            ($Bytes[0..2] -join ',') | Should -Not -Be '239,187,191'
            [System.IO.File]::ReadAllText($FunctionPath).Contains("`r") | Should -BeFalse
        }

        It "Uses the line endings of the existing function files" {
            $ExistingPath = Join-Path -Path (Join-Path -Path (Join-Path -Path $Root -ChildPath $ModuleName) -ChildPath 'Private') -ChildPath 'Existing.ps1'
            [System.IO.File]::WriteAllText($ExistingPath, "function Existing {`r`n    return 1`r`n}`r`n")

            $null = & $NewCommand -Name $GetName @PublicParameter

            $Text = [System.IO.File]::ReadAllText($FunctionPath)
            $Text.Contains("`r`n") | Should -BeTrue
            [regex]::Matches($Text, '(?<!\r)\n').Count | Should -Be 0
        }

    }

    Context "SupportsShouldProcess" {

        It "Adds SupportsShouldProcess & ShouldProcess to the state changing function <Name>" -ForEach $StateChangingCase {
            $null = & $NewCommand -Name $Name @PublicParameter

            $Path = Get-TestPath -Root $Root -Segment ($PublicSegment + "$Name.ps1")
            (Get-FunctionInfo -Path $Path).Binding | Should -Contain 'SupportsShouldProcess'
            (Get-FunctionInfo -Path $Path).ParseError.Count | Should -Be 0
            [System.IO.File]::ReadAllText($Path) | Should -Match '\$PSCmdlet\.ShouldProcess\('
        }

        It "Does not add SupportsShouldProcess to the read only function <Name>" -ForEach $ReadOnlyCase {
            $null = & $NewCommand -Name $Name @PublicParameter

            $Path = Get-TestPath -Root $Root -Segment ($PublicSegment + "$Name.ps1")
            (Get-FunctionInfo -Path $Path).Binding | Should -Not -Contain 'SupportsShouldProcess'
            [System.IO.File]::ReadAllText($Path) | Should -Not -Match 'ShouldProcess'
        }

        It "Uses the verb & noun in the ShouldProcess call" {
            $null = & $NewCommand -Name $SetName @PublicParameter

            $Path = Get-TestPath -Root $Root -Segment ($PublicSegment + "$SetName.ps1")
            [System.IO.File]::ReadAllText($Path) | Should -Match ([regex]::Escape("`$PSCmdlet.ShouldProcess('$($NounPrefix)Example', 'Set')"))
        }

    }

    Context "Validation" {

        It "Rejects the unapproved verb <Verb>" -ForEach @(@{ Verb = 'Fetch' }, @{ Verb = 'Create' }, @{ Verb = 'Delete' }) {
            { & $NewCommand -Name "$Verb-$($NounPrefix)Example" @PublicParameter } | Should -Throw -ExpectedMessage ([WildcardPattern]::Escape("The verb [ $Verb ] of [ $Verb-$($NounPrefix)Example ] is not an approved PowerShell verb") + '*')
            Get-ChildItem -Path $Root -Filter '*.ps1' -Recurse -File | Where-Object { $_.Name -like "$Verb-*" } | Should -BeNullOrEmpty
        }

        It "Rejects a verb that is not written as the approved verb" {
            { & $NewCommand -Name "get-$($NounPrefix)Example" @PublicParameter } | Should -Throw -ExpectedMessage ([WildcardPattern]::Escape("The verb [ get ] of [ get-$($NounPrefix)Example ] must be written as [ Get ]"))
        }

        It "Rejects the name <Value>" -ForEach @(@{ Value = 'GetExample' }, @{ Value = 'Get-' }, @{ Value = 'Get-Example-Name' }, @{ Value = 'Get-1Example' }, @{ Value = 'Get Example' }) {
            { & $NewCommand -Name $Value @PublicParameter } | Should -Throw -ExpectedMessage '*is not valid*Verb-Noun*'
        }

        It "Rejects a noun that does not start with the module prefix" {
            { & $NewCommand -Name 'Get-Example' @PublicParameter } | Should -Throw -ExpectedMessage ([WildcardPattern]::Escape("The noun [ Example ] of [ Get-Example ] must start with [ $NounPrefix ]") + '*')
        }

        It "Rejects a noun that is not PascalCase" {
            { & $NewCommand -Name "Get-$($NounPrefix)example" @PublicParameter } | Should -Throw -ExpectedMessage '*must be PascalCase*'
        }

        It "Rejects the category <Value>" -ForEach @(@{ Value = '..' }, @{ Value = '..\Other' }, @{ Value = 'Sub/Folder' }, @{ Value = 'Sub\Folder' }, @{ Value = 'C:\Temp' }) {
            { & $NewCommand -Name $GetName -Category $Value } | Should -Throw -ExpectedMessage "*can not contain path separators or '..'*"
        }

        It "Rejects a category that is not PascalCase" {
            { & $NewCommand -Name $GetName -Category 'example' } | Should -Throw -ExpectedMessage '*must be PascalCase*'
        }

        It "Requires a category" {
            $Command = Get-Command -Name $NewCommand
            $Command.Parameters['Category'].Attributes.Where({ $_ -is [System.Management.Automation.ParameterAttribute] }).Mandatory | Should -BeTrue
        }

        It "Rejects a root path without the module manifest" {
            $EmptyRoot = Join-Path -Path $TestDrive -ChildPath 'Empty'
            $null = New-Item -Path $EmptyRoot -ItemType Directory -Force

            { & $NewCommand -Name $GetName @PublicParameter -RootPath $EmptyRoot } | Should -Throw -ExpectedMessage '*The module manifest*was not found*'
        }

    }

    Context "Existing files" {

        It "Does not overwrite an existing function file without -Force" {
            $null = & $NewCommand -Name $GetName @PublicParameter
            [System.IO.File]::WriteAllText($FunctionPath, 'function Custom {}')

            { & $NewCommand -Name $GetName @PublicParameter } | Should -Throw -ExpectedMessage '*already exists, use -Force to overwrite it*'
            [System.IO.File]::ReadAllText($FunctionPath) | Should -Be 'function Custom {}'
        }

        It "Overwrites an existing function file with -Force" {
            $null = & $NewCommand -Name $GetName @PublicParameter
            [System.IO.File]::WriteAllText($FunctionPath, 'function Custom {}')

            $Result = @(& $NewCommand -Name $GetName @PublicParameter -Force)

            @($Result | Where-Object { $_.Type -eq 'Function' })[0].Action | Should -Be 'Overwritten'
            (Get-FunctionInfo -Path $FunctionPath).Function[0].Name | Should -Be $GetName
        }

        It "Does not create a function that already exists in another folder" {
            $OtherPath = Get-TestPath -Root $Root -Segment @('Private', 'Other', "$GetName.ps1")
            $null = New-Item -Path (Split-Path -Path $OtherPath -Parent) -ItemType Directory -Force
            [System.IO.File]::WriteAllText($OtherPath, 'function Custom {}')

            { & $NewCommand -Name $GetName @PublicParameter -Force } | Should -Throw -ExpectedMessage '*already exists in*'
            $FunctionPath | Should -Not -Exist
        }

    }

    Context "-WhatIf" {

        It "Does not write any file" {
            $ManifestBefore = [System.IO.File]::ReadAllBytes($ManifestPath)
            $FilesBefore    = @(Get-ChildItem -Path $Root -Recurse -File).Count

            $Result = @(& $NewCommand -Name $SetName @PublicParameter -WhatIf)
            $PrivateResult = @(& $NewCommand -Name $PrivateName -Category $Category -Scope Private -WhatIf)

            $Result.Count | Should -Be 0
            $PrivateResult.Count | Should -Be 0
            @(Get-ChildItem -Path $Root -Recurse -File).Count | Should -Be $FilesBefore
            (Get-TestPath -Root $Root -Segment ($PublicSegment + "$SetName.ps1")) | Should -Not -Exist
            [System.IO.File]::ReadAllBytes($ManifestPath) -join ',' | Should -Be ($ManifestBefore -join ',')
            Test-Path -Path (Join-Path -Path $Root -ChildPath 'tests') | Should -BeFalse
        }

        It "Does not create the category folder" {
            $null = & $NewCommand -Name $GetName -Category $Category -Scope Private -WhatIf

            (Join-Path -Path (Join-Path -Path (Join-Path -Path $Root -ChildPath $ModuleName) -ChildPath 'Private') -ChildPath $Category) | Should -Not -Exist
        }

    }

    Context "Test file" {

        It "Creates the test file of a public function or tells where to add the tests" {
            $Result = @(& $NewCommand -Name $GetName @PublicParameter)

            if ($TestPathPublic) {
                $TestPath = Join-Path -Path (Join-Path -Path $Root -ChildPath 'tests') -ChildPath ($TestPathPublic.Replace('{Category}', $Category).Replace('{Name}', $GetName).Replace('/', [System.IO.Path]::DirectorySeparatorChar))
                $TestPath | Should -Exist
                @($Result | Where-Object { $_.Type -eq 'Test' })[0].Path | Should -Be $TestPath
                Should -Invoke -CommandName Write-Information -Times 0 -Exactly
            }
            else {
                @($Result | Where-Object { $_.Type -eq 'Test' }).Count | Should -Be 0
                $Hint = "This repository has no test file per function, add the tests of [ $GetName ] to [ $TestHintPublic ]"
                Should -Invoke -CommandName Write-Information -Times 1 -Exactly -ParameterFilter { $MessageData -eq $Hint }
            }
        }

        It "Creates the test file of a private function or tells where to add the tests" {
            $Result = @(& $NewCommand -Name $PrivateName -Category $Category -Scope Private)

            if ($TestPathPrivate) {
                $TestPath = Join-Path -Path (Join-Path -Path $Root -ChildPath 'tests') -ChildPath ($TestPathPrivate.Replace('{Category}', $Category).Replace('{Name}', $PrivateName).Replace('/', [System.IO.Path]::DirectorySeparatorChar))
                $TestPath | Should -Exist
                @($Result | Where-Object { $_.Type -eq 'Test' })[0].Path | Should -Be $TestPath
                Should -Invoke -CommandName Write-Information -Times 0 -Exactly
            }
            else {
                @($Result | Where-Object { $_.Type -eq 'Test' }).Count | Should -Be 0
                $Hint = "This repository has no test file per function, add the tests of [ $PrivateName ] to [ $TestHintPrivate ]"
                Should -Invoke -CommandName Write-Information -Times 1 -Exactly -ParameterFilter { $MessageData -eq $Hint }
            }
        }


    }

    Context "Module manifest" {

        It "Updates the manifest with Update-ModuleManifestExports.ps1" {
            $Result = @(& $NewCommand -Name $GetName @PublicParameter)

            @($Result | Where-Object { $_.Type -eq 'Manifest' }).Count | Should -Be 1
            $Manifest = Import-PowerShellDataFile -Path $ManifestPath
            $Manifest.FunctionsToExport | Should -Contain $GetName
            $Manifest.NestedModules | Should -Contain ((@($PublicSegment) + "$GetName.ps1") -join '/')
        }

        It "Updates the manifest with both a public & a private function" {
            $null = & $NewCommand -Name $GetName @PublicParameter
            $null = & $NewCommand -Name $PrivateName -Category $Category -Scope Private

            $Manifest = Import-PowerShellDataFile -Path $ManifestPath
            $Manifest.FunctionsToExport | Should -Contain $GetName
            $Manifest.FunctionsToExport | Should -Contain $PrivateName
            $Manifest.NestedModules | Should -Contain "Private/$Category/$PrivateName.ps1"
        }

        It "Does not run Update-ModuleManifestExports.ps1 with -WhatIf" {
            $Before = [System.IO.File]::ReadAllText($ManifestPath)

            $null = & $NewCommand -Name $GetName @PublicParameter -WhatIf

            [System.IO.File]::ReadAllText($ManifestPath) | Should -Be $Before
        }

        It "Warns with the command to run when -RootPath is not the repository of the script" {
            $OtherRoot      = Initialize-TestRepository
            $OtherManifest  = Join-Path -Path (Join-Path -Path $OtherRoot -ChildPath $ModuleName) -ChildPath "$ModuleName.psd1"
            $Before         = [System.IO.File]::ReadAllText($OtherManifest)

            $Result = @(& $NewCommand -Name $GetName @PublicParameter -RootPath $OtherRoot -WarningVariable Warnings -WarningAction SilentlyContinue)

            (Get-TestPath -Root $OtherRoot -Segment ($PublicSegment + "$GetName.ps1")) | Should -Exist
            @($Result | Where-Object { $_.Type -eq 'Manifest' }).Count | Should -Be 0
            @($Warnings) -join ' ' | Should -BeLike "*Run: ./build/$HelperName -ModuleName $ModuleName*"
            [System.IO.File]::ReadAllText($OtherManifest) | Should -Be $Before
        }
    }

}
