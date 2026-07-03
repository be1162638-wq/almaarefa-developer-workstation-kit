Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$VersionPath = Join-Path $Root "VERSION"
if (-not (Test-Path $VersionPath)) {
    throw "VERSION file not found at $VersionPath"
}

$Version = (Get-Content -Path $VersionPath -Raw).Trim()
if ($Version -ne "1.1.0") {
    throw "Expected VERSION to be 1.1.0, found '$Version'"
}

$DistDir = Join-Path $Root "dist"
$PackageName = "almaarefa-developer-workstation-kit_v$Version"
$ZipPath = Join-Path $DistDir "$PackageName.zip"
$ShaPath = Join-Path $DistDir "$PackageName.sha256.txt"
$ManifestPath = Join-Path $DistDir "MANIFEST_v$Version.json"
$StageDir = Join-Path $DistDir "_stage_$PackageName"

New-Item -ItemType Directory -Path $DistDir -Force | Out-Null
if (Test-Path $StageDir) { Remove-Item -Path $StageDir -Recurse -Force }
New-Item -ItemType Directory -Path $StageDir -Force | Out-Null

$RootResolved = (Resolve-Path $Root).Path
function Get-RelativePathSafe($Base,$Full){
    $baseFull=(Resolve-Path $Base).Path.TrimEnd('\','/')
    $fullPath=(Resolve-Path $Full).Path
    if($fullPath.StartsWith($baseFull,[StringComparison]::OrdinalIgnoreCase)){
        return $fullPath.Substring($baseFull.Length).TrimStart('\','/')
    }
    return $fullPath
}
$StageResolved = (Resolve-Path $StageDir).Path
if (-not $StageResolved.StartsWith((Resolve-Path $DistDir).Path, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Stage directory is outside dist."
}

$excludeTop = @(".git", "dist", "reports", "node_modules")
$files = Get-ChildItem -Path $Root -Recurse -File | Where-Object {
    $relative = (Get-RelativePathSafe $RootResolved $_.FullName)
    $top = ($relative -split '[\\/]')[0]
    $excludeTop -notcontains $top
}

$manifestFiles = New-Object System.Collections.Generic.List[object]

foreach ($file in $files) {
    $relative = (Get-RelativePathSafe $RootResolved $file.FullName)
    $target = Join-Path $StageDir $relative
    $targetDir = Split-Path -Parent $target
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
    Copy-Item -Path $file.FullName -Destination $target -Force

    $hash = Get-FileHash -Algorithm SHA256 -Path $file.FullName
    $manifestFiles.Add([pscustomobject]@{
        path = $relative.Replace("\", "/")
        bytes = $file.Length
        sha256 = $hash.Hash.ToLowerInvariant()
    })
}

if (Test-Path $ZipPath) { Remove-Item -Path $ZipPath -Force }
if (Test-Path $ShaPath) { Remove-Item -Path $ShaPath -Force }
if (Test-Path $ManifestPath) { Remove-Item -Path $ManifestPath -Force }

Compress-Archive -Path (Join-Path $StageDir "*") -DestinationPath $ZipPath -Force
$zipHash = (Get-FileHash -Algorithm SHA256 -Path $ZipPath).Hash.ToLowerInvariant()
Set-Content -Path $ShaPath -Value "$zipHash  $(Split-Path -Leaf $ZipPath)" -Encoding ASCII

$manifest = [pscustomobject]@{
    name = "almaarefa-developer-workstation-kit"
    version = $Version
    createdAt = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    zip = (Split-Path -Leaf $ZipPath)
    zipSha256 = $zipHash
    files = @($manifestFiles | Sort-Object path)
    upload = $false
}

$manifest | ConvertTo-Json -Depth 6 | Set-Content -Path $ManifestPath -Encoding UTF8
Remove-Item -Path $StageDir -Recurse -Force

Write-Host "Created local release package only."
Write-Host "ZIP: $ZipPath"
Write-Host "SHA256: $ShaPath"
Write-Host "Manifest: $ManifestPath"
Write-Host "No upload was performed."

