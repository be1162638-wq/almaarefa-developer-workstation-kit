param(
    [string]$Repository = "almaarefa-developer-workstation-kit",
    [string]$Tag = "v1.0.0"
)

$ErrorActionPreference = "Stop"
$KitRoot = Split-Path -Parent $PSScriptRoot
$DistDir = Join-Path $KitRoot "dist"
$Zip = Get-ChildItem -LiteralPath $DistDir -Filter "*.zip" | Sort-Object LastWriteTime -Descending | Select-Object -First 1

if (-not $Zip) {
    throw "No ZIP found in dist. Run package_release.ps1 first."
}

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    throw "GitHub CLI was not found."
}

gh auth status

Write-Host "This optional script publishes the local ZIP to GitHub Releases for repository: $Repository"
Write-Host "ZIP: $($Zip.FullName)"
Write-Host "Tag: $Tag"
Write-Host "It does not run ERP, database, VPS, deploy, or sync commands."
$Confirm = Read-Host "Publish this release? Type YES"
if ($Confirm -ne "YES") {
    Write-Host "Cancelled."
    exit 1
}

gh release create $Tag $Zip.FullName --repo $Repository --title $Tag --notes-file (Join-Path $KitRoot "RELEASE_NOTES_TEMPLATE.md")
