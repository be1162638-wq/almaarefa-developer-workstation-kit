Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$VersionPath = Join-Path $Root "VERSION"
$Repo = "be1162638-wq/almaarefa-developer-workstation-kit"
$ApiUrl = "https://api.github.com/repos/$Repo/releases/latest"

if (-not (Test-Path $VersionPath)) {
    throw "VERSION file not found at $VersionPath"
}

$CurrentVersion = (Get-Content -Path $VersionPath -Raw).Trim()
Write-Host "Checking latest GitHub release for https://github.com/$Repo"
Write-Host "No files will be installed or overwritten."
Write-Host ""

try {
    $release = Invoke-RestMethod -Uri $ApiUrl -Headers @{ "User-Agent" = "almaarefa-developer-workstation-kit" }
}
catch {
    Write-Error "Unable to read latest release: $($_.Exception.Message)"
    exit 1
}

$latestVersion = (($release.tag_name -as [string]) -replace '^[vV]', '')
$releaseUrl = $release.html_url
$zipAsset = $release.assets | Where-Object { $_.name -match '\.zip$' } | Select-Object -First 1

if ($null -ne $zipAsset) {
    $zipUrl = $zipAsset.browser_download_url
    $zipName = $zipAsset.name
}
else {
    $zipUrl = $release.zipball_url
    $zipName = "almaarefa-developer-workstation-kit_$($release.tag_name).zip"
}

Write-Host "Current version: $CurrentVersion"
Write-Host "Latest version:  $latestVersion"
Write-Host "Release URL:     $releaseUrl"
Write-Host "ZIP URL:         $zipUrl"
Write-Host ""
Write-Host "This checker does not auto-install and does not overwrite kit files."

$answer = Read-Host "Download the release ZIP to your Downloads folder? Type YES to download"
if ($answer -ne "YES") {
    Write-Host "Download skipped."
    exit 0
}

$downloads = Join-Path $HOME "Downloads"
if (-not (Test-Path $downloads)) {
    New-Item -ItemType Directory -Path $downloads -Force | Out-Null
}

$target = Join-Path $downloads $zipName
if (Test-Path $target) {
    $base = [IO.Path]::GetFileNameWithoutExtension($zipName)
    $ext = [IO.Path]::GetExtension($zipName)
    $target = Join-Path $downloads "$base`_$(Get-Date -Format 'yyyyMMdd_HHmmss')$ext"
}

Invoke-WebRequest -Uri $zipUrl -OutFile $target -Headers @{ "User-Agent" = "almaarefa-developer-workstation-kit" }
Write-Host "Downloaded ZIP: $target"
