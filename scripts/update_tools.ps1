Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Write-Host "Almaarefa Developer Workstation Kit v1.1.0 - Update Installed Developer Tools"
Write-Host "Scope: workstation developer tools only."
Write-Host "This script does not touch Almaarefa ERP, VPS components, or databases."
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

$wingetPath = Get-ToolPath -Command "winget.exe"
if ($null -eq $wingetPath) {
    $results.Add((Add-Result -Name "winget upgrade" -Passed $true -Notes "Skipped because winget.exe was not found."))
}
elseif (Confirm-Step -Prompt "Run winget upgrade for installed workstation developer tools?") {
    try {
        & $wingetPath upgrade --all --accept-package-agreements --accept-source-agreements
        $results.Add((Add-Result -Name "winget upgrade" -Passed ($LASTEXITCODE -eq 0) -Notes "winget exit code $LASTEXITCODE"))
    }
    catch {
        $results.Add((Add-Result -Name "winget upgrade" -Passed $false -Notes $_.Exception.Message))
    }
}
else {
    $results.Add((Add-Result -Name "winget upgrade" -Passed $true -Notes "Skipped by user."))
}

$npmPath = Get-ToolPath -Command "npm.cmd"
if ($null -eq $npmPath) {
    $results.Add((Add-Result -Name "OpenAI Codex npm update" -Passed $true -Notes "Skipped because npm.cmd was not found."))
}
elseif (Confirm-Step -Prompt "Run npm.cmd update -g @openai/codex?") {
    try {
        & $npmPath update -g "@openai/codex"
        $results.Add((Add-Result -Name "OpenAI Codex npm update" -Passed ($LASTEXITCODE -eq 0) -Notes "npm.cmd exit code $LASTEXITCODE"))
    }
    catch {
        $results.Add((Add-Result -Name "OpenAI Codex npm update" -Passed $false -Notes $_.Exception.Message))
    }
}
else {
    $results.Add((Add-Result -Name "OpenAI Codex npm update" -Passed $true -Notes "Skipped by user."))
}

Write-Host ""
Write-Host "PASS/FAIL summary"
$results | Format-Table Name, Status, Notes -AutoSize

if (($results | Where-Object { $_.Status -eq "FAIL" }).Count -gt 0) {
    exit 1
}

exit 0
