Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Write-Host "Almaarefa Developer Workstation Kit v1.1.0 - Full Developer Tools"
Write-Host "Scope: workstation developer tools only."
Write-Host "This script does not install Almaarefa ERP, PostgreSQL Server, databases, or VPS components."
Write-Host "No automatic reboot is performed."
Write-Host "No Windows feature changes are made without explicit confirmation."
Write-Host ""

function Confirm-Step {
    param([Parameter(Mandatory = $true)][string]$Prompt)
    $answer = Read-Host "$Prompt Type YES to continue"
    return $answer -eq "YES"
}

function Get-ToolPath {
    param([Parameter(Mandatory = $true)][string]$Command)
    $found = Get-Command $Command -ErrorAction SilentlyContinue
    if ($null -eq $found) { return $null }
    return $found.Source
}

function Add-Result {
    param([string]$Name, [bool]$Passed, [string]$Notes)
    [pscustomobject]@{
        Name = $Name
        Status = if ($Passed) { "PASS" } else { "FAIL" }
        Notes = $Notes
    }
}

$results = New-Object System.Collections.Generic.List[object]

if (Confirm-Step -Prompt "Run the core developer tools installer first?") {
    & (Join-Path $PSScriptRoot "install_core_tools.ps1")
    $results.Add((Add-Result -Name "Core developer tools" -Passed ($LASTEXITCODE -eq 0) -Notes "install_core_tools.ps1 exit code $LASTEXITCODE"))
}
else {
    $results.Add((Add-Result -Name "Core developer tools" -Passed $true -Notes "Skipped by user."))
}

$wingetPath = Get-ToolPath -Command "winget.exe"
if ($null -eq $wingetPath) {
    $results.Add((Add-Result -Name "winget available" -Passed $false -Notes "winget.exe not found on PATH. Heavy tools skipped."))
}
else {
    $heavyPackages = @(
        @{ Id = "Docker.DockerDesktop"; Name = "Docker Desktop"; Warning = "Large install. May require logout, restart, virtualization, or manual WSL setup." },
        @{ Id = "Microsoft.WSL"; Name = "WSL"; Warning = "May require Windows optional features and restart. This script will not reboot automatically." },
        @{ Id = "Canonical.Ubuntu.2404"; Name = "Ubuntu for WSL"; Warning = "Requires WSL support. This script will not configure a Linux distribution automatically." },
        @{ Id = "Microsoft.VisualStudio.2022.BuildTools"; Name = "Visual Studio Build Tools"; Warning = "Large install. May take significant disk space and time." }
    )

    foreach ($package in $heavyPackages) {
        Write-Host ""
        Write-Host "$($package.Name): $($package.Warning)"
        if (-not (Confirm-Step -Prompt "Install or verify $($package.Name) via winget?")) {
            $results.Add((Add-Result -Name $package.Name -Passed $true -Notes "Skipped by user."))
            continue
        }

        try {
            & $wingetPath install --id $package.Id --exact --accept-package-agreements --accept-source-agreements
            $results.Add((Add-Result -Name $package.Name -Passed ($LASTEXITCODE -eq 0) -Notes "winget exit code $LASTEXITCODE"))
        }
        catch {
            $results.Add((Add-Result -Name $package.Name -Passed $false -Notes $_.Exception.Message))
        }
    }
}

Write-Host ""
Write-Host "PASS/FAIL summary"
$results | Format-Table Name, Status, Notes -AutoSize

if (($results | Where-Object { $_.Status -eq "FAIL" }).Count -gt 0) {
    exit 1
}

exit 0
