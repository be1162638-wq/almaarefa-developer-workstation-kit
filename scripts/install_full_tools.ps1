param(
    [switch]$Install,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$KitRoot = Split-Path -Parent $PSScriptRoot
$CoreScript = Join-Path $PSScriptRoot "install_core_tools.ps1"
$ConfigPath = Join-Path $KitRoot "config\tools.full.json"
$Config = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json

if (-not $Install -or $DryRun) {
    Write-Host "DryRun: full developer tools that would be installed:"
    & $CoreScript -DryRun
    $Config.additional_tools | ForEach-Object { Write-Host "- $($_.name)" }
    Write-Host "Heavy tools require separate confirmation during real installation."
    Write-Host "No install command executed."
    exit 0
}

Write-Host "This installs developer tools only. It does not install or run any ERP system."
$Confirm = Read-Host "Continue with full developer tools installation? Type YES"
if ($Confirm -ne "YES") {
    Write-Host "Cancelled."
    exit 1
}

& $CoreScript -Install

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw "winget was not found. Install App Installer from Microsoft Store first."
}

foreach ($Tool in $Config.additional_tools) {
    if ($Tool.heavy -eq $true) {
        Write-Warning "$($Tool.name) is a heavy tool. It may need large downloads, admin rights, or restart."
        Write-Warning "This script will never reboot automatically."
        $HeavyConfirm = Read-Host "Install $($Tool.name)? Type YES"
        if ($HeavyConfirm -ne "YES") {
            Write-Host "Skipped heavy tool: $($Tool.name)"
            continue
        }
    }
    if ($Tool.winget_id) {
        Write-Host "Installing: $($Tool.name)"
        winget install --id $Tool.winget_id --exact --accept-package-agreements --accept-source-agreements
    }
}

Write-Host "WSL 2 guidance/check:"
if (Get-Command wsl -ErrorAction SilentlyContinue) {
    wsl --status
} else {
    Write-Warning "WSL command not found. Install WSL manually from official Microsoft documentation if needed."
}

Write-Host "Full developer tools installation step completed."
Write-Host "No automatic reboot was requested."
Write-Host "No ERP command was run. No database command was run. No VPS command was run."
