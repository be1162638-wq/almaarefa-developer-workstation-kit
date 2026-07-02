$ErrorActionPreference = "Stop"

Write-Host "This updates installed developer tools only."
Write-Host "It does not touch Almaarefa ERP, databases, VPS, deploy, or sync."
$Confirm = Read-Host "Continue with developer tools update? Type YES"
if ($Confirm -ne "YES") {
    Write-Host "Cancelled."
    exit 1
}

if (Get-Command winget -ErrorAction SilentlyContinue) {
    winget upgrade --all --accept-package-agreements --accept-source-agreements
} else {
    Write-Warning "winget not found. Skipping winget upgrade."
}

if (Get-Command npm.cmd -ErrorAction SilentlyContinue) {
    npm.cmd update -g "@openai/codex"
} else {
    Write-Warning "npm.cmd not found. Skipping Codex CLI update."
}

Write-Host "Developer tools update step completed."
Write-Host "No ERP command was run. No database command was run. No VPS command was run."
