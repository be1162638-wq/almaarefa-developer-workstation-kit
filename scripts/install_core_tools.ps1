param(
    [switch]$Install,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$KitRoot = Split-Path -Parent $PSScriptRoot
$ConfigPath = Join-Path $KitRoot "config\tools.core.json"
$Config = Get-Content -LiteralPath $ConfigPath -Raw | ConvertFrom-Json

if (-not $Install -or $DryRun) {
    Write-Host "DryRun: core developer tools that would be installed:"
    $Config.tools | ForEach-Object { Write-Host "- $($_.name)" }
    Write-Host "No install command executed."
    exit 0
}

Write-Host "This installs developer tools only. It does not install or run any ERP system."
$Confirm = Read-Host "Continue with core developer tools installation? Type YES"
if ($Confirm -ne "YES") {
    Write-Host "Cancelled."
    exit 1
}

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw "winget was not found. Install App Installer from Microsoft Store first."
}

foreach ($Tool in $Config.tools) {
    if ($Tool.winget_id) {
        Write-Host "Installing: $($Tool.name)"
        winget install --id $Tool.winget_id --exact --accept-package-agreements --accept-source-agreements
    }
}

if (Get-Command npm.cmd -ErrorAction SilentlyContinue) {
    Write-Host "Installing OpenAI Codex CLI through npm.cmd"
    npm.cmd install -g "@openai/codex"
} else {
    Write-Warning "npm.cmd not found. Install Node.js LTS first, then install @openai/codex."
}

Write-Host "Core developer tools installation step completed."
Write-Host "No ERP command was run. No database command was run. No VPS command was run."
