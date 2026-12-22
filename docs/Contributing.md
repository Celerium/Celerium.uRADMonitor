---
title: Contributing
parent: Home
nav_order: 3
---

[Source Contributing Guide](https://github.com/Celerium/Celerium.uRADMonitor/blob/main/.github/CONTRIBUTING.md)

---

# Contributing to Celerium.uRADMonitor

Thank you for helping improve Celerium.uRADMonitor! This guide explains how to report a problem, suggest a change, & submit a pull request.

## Report a bug or ask for help

- Search the [existing issues](https://github.com/Celerium/Celerium.uRADMonitor/issues) first, someone may already have reported it.
- If nothing matches, [open a new issue](https://github.com/Celerium/Celerium.uRADMonitor/issues/new/choose) & pick the form that fits: bug report, feature request, documentation request, or help request.
- Never post API keys, tokens, passwords, or customer data. Redact them from code samples & logs.
- Report security vulnerabilities privately, as described in the [security policy](https://github.com/Celerium/Celerium.uRADMonitor/blob/main/.github/SECURITY.md).

## Suggest a feature or a change

- Open a [feature request](https://github.com/Celerium/Celerium.uRADMonitor/issues/new?template=feature_request.yml) that describes the problem & the outcome you would like.
- Discuss larger changes in an issue before you start writing code.

## Submit a pull request

1. Fork the repository & create a branch from `main`.
2. Make your change & follow the [code standards](#code-standards).
3. Add or update the Pester tests & the comment-based help.
4. Run the tests on Windows PowerShell 5.1 & PowerShell 7+ (see [Development workflow](#development-workflow)).
5. Open a pull request & complete the pull request template.

Pull requests are reviewed as time allows. Code cleanup is usually merged when the next version is released.

## Development workflow

All the build scripts are in the `build` folder. `<Version>` is the `ModuleVersion` in `Celerium.uRADMonitor/Celerium.uRADMonitor.psd1`.

```powershell
# Install or update the build & test prerequisites
./build/Install-Prerequisites.ps1

# Add a new function or regenerate the generated functions, the module specific notes below explain how
Get-Help ./build/New-Command.ps1 -Full

# Test the source module, build the module, & test the built module
./build/Invoke-PesterTests.ps1 -Version <Version> -BuildTarget notBuilt
./build/Invoke-ModuleBuild.ps1 -Version <Version>
./build/Invoke-PesterTests.ps1 -Version <Version> -BuildTarget built

# Regenerate the documentation in the docs folder
./build/Invoke-HelpContent.ps1
```

- Run the tests with Windows PowerShell 5.1 (`powershell.exe`) & PowerShell 7+ (`pwsh`). The CI workflow runs them on every supported platform.
- The documentation in `docs` is generated from the comment-based help. Update the help, not the markdown.
- The built module (`build/Celerium.uRADMonitor/<Version>`) is not committed.

## Code standards

- Use PascalCase for functions, parameters, variables, & scripts, & an approved verb (`Get-Verb`) for every function.
- Use full command names, never aliases.
- Code must run on Windows PowerShell 5.1 & PowerShell 7+. Do not use `??`, `?.`, the ternary operator, `&&` / `||`, or `ForEach-Object -Parallel`.
- Build paths with `Join-Path`.
- Commands that change state support `-WhatIf` & `-Confirm` (`SupportsShouldProcess`).
- Unit tests are offline & repeatable: mock every API request & only use made-up values. Tests that need a real API or the internet are tagged (such as `Live` or `Online`).

## Module specific notes

- The functions are hand written. Scaffold one with `./build/New-Command.ps1 -Name <Verb-Noun> -Category <Category>` (add `-Scope Private` for a private function). The noun must start with `uRADMonitor` & the script adds the matching `URM` alias (`Get-uRADMonitorDevice` & `Get-URMDevice`).
- The script adds the function to `Celerium.uRADMonitor/Celerium.uRADMonitor.psd1` through `./build/Update-ModuleManifestExports.ps1`. Run it yourself after you rename or remove a function (`-Check` only validates). CI fails when the manifest is out of date.
- Every function must be listed in the tracking file `docs/endpoints.csv`, the tests check it.
- The optional `Live` tests (`tests/Live`) send read-only requests to the real API & are skipped by default. They need `URADMONITOR_USER_ID`, `URADMONITOR_USER_KEY` (or `URADMONITOR_API_KEY`), & `URADMONITOR_DEVICE_ID`. `URADMONITOR_LOCAL_IP` is optional & enables the tests of a unit on your local network: `./build/Invoke-PesterTests.ps1 -Version <Version> -BuildTarget notBuilt -IncludeTag Live -ExcludeTag Online`.
---

Thank you! :heart:
