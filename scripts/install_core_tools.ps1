Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Write-Host "Almaarefa Developer Workstation Kit v1.1.0 - Core Developer Tools"
Write-Host "Scope: workstation developer tools only."
Write-Host "This script does not install Almaarefa ERP, PostgreSQL Server, databases, or VPS components."
Write-Host "No global PowerShell execution policy changes are made."
Write-Host ""

function Get-ToolPath {
    param([Parameter(Mandatory = $true)][string]$Command)
    $found = Get-Command $Command -ErrorAction SilentlyContinue
    if ($null -eq $found) { return $null }
    return $found.Source
}

function Add-Result {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][bool]$Passed,
        [Parameter(Mandatory = $true)][string]$Notes
    )

    [pscustomobject]@{
        Name = $Name
        Status = if ($Passed) { "PASS" } else { "FAIL" }
        Notes = $Notes
    }
}

$results = New-Object System.Collections.Generic.List[object]
$wingetPath = Get-ToolPath -Command "winget.exe"

if ($null -eq $wingetPath) {
    Write-Host "winget.exe was not found. Core winget packages will be skipped."
    $results.Add((Add-Result -Name "winget available" -Passed $false -Notes "winget.exe not found on PATH."))
}
else {
    $results.Add((Add-Result -Name "winget available" -Passed $true -Notes $wingetPath))
    $packages = @(
        @{ Id = "Git.Git"; Name = "Git" },
        @{ Id = "GitHub.cli"; Name = "GitHub CLI" },
        @{ Id = "Microsoft.VisualStudioCode"; Name = "Visual Studio Code" },
        @{ Id = "OpenJS.NodeJS.LTS"; Name = "Node.js LTS" },
        @{ Id = "Python.Python.3.12"; Name = "Python 3.12" }
    )

    foreach ($package in $packages) {
        Write-Host ""
        Write-Host "Installing or verifying $($package.Name) via winget..."
        try {
            & $wingetPath install --id $package.Id --exact --accept-package-agreements --accept-source-agreements
            $results.Add((Add-Result -Name $package.Name -Passed ($LASTEXITCODE -eq 0) -Notes "winget exit code $LASTEXITCODE"))
        }
        catch {
            $results.Add((Add-Result -Name $package.Name -Passed $false -Notes $_.Exception.Message))
        }
    }
}

$npmPath = Get-ToolPath -Command "npm.cmd"
if ($null -eq $npmPath) {
    $results.Add((Add-Result -Name "OpenAI Codex" -Passed $false -Notes "npm.cmd not found. Install Node.js first, then rerun."))
}
else {
    Write-Host ""
    Write-Host "Installing or updating @openai/codex via npm.cmd..."
    try {
        & $npmPath install -g "@openai/codex"
        $results.Add((Add-Result -Name "OpenAI Codex" -Passed ($LASTEXITCODE -eq 0) -Notes "npm.cmd exit code $LASTEXITCODE"))
    }
    catch {
        $results.Add((Add-Result -Name "OpenAI Codex" -Passed $false -Notes $_.Exception.Message))
    }
}

Write-Host ""
Write-Host "PASS/FAIL summary"
$results | Format-Table Name, Status, Notes -AutoSize

if (($results | Where-Object { $_.Status -eq "FAIL" }).Count -gt 0) {
    exit 1
}

exit 0
