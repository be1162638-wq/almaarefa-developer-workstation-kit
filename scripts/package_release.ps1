$ErrorActionPreference = "Stop"
$KitRoot = Split-Path -Parent $PSScriptRoot
$DistDir = Join-Path $KitRoot "dist"
New-Item -ItemType Directory -Path $DistDir -Force | Out-Null

$Version = "v1.0.0"
$PackageName = "almaarefa-developer-workstation-kit_$Version"
$ZipPath = Join-Path $DistDir "$PackageName.zip"
$ChecksumPath = Join-Path $DistDir "$PackageName.sha256.txt"
$ManifestPath = Join-Path $DistDir "MANIFEST.json"

if (Test-Path -LiteralPath $ZipPath) {
    Remove-Item -LiteralPath $ZipPath -Force
}
if (Test-Path -LiteralPath $ChecksumPath) {
    Remove-Item -LiteralPath $ChecksumPath -Force
}

$Files = Get-ChildItem -LiteralPath $KitRoot -Recurse -File |
    Where-Object {
        $_.FullName -notlike (Join-Path $DistDir "*") -and
        $_.FullName -notlike (Join-Path (Join-Path $KitRoot "reports") "*")
    } |
    Sort-Object FullName

$Manifest = [ordered]@{
    package = "almaarefa-developer-workstation-kit"
    version = $Version
    generated_at = (Get-Date).ToString("o")
    files = @($Files | ForEach-Object {
        [ordered]@{
            path = $_.FullName.Substring($KitRoot.Length + 1)
            length = $_.Length
            sha256 = (Get-FileHash -Algorithm SHA256 -LiteralPath $_.FullName).Hash
        }
    })
    safety = [ordered]@{
        tools_only = $true
        erp_touched = $false
        database_touched = $false
        vps_touched = $false
        uploaded = $false
    }
}
$Manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $ManifestPath -Encoding UTF8

$TempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("almaarefa_dev_kit_package_" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $TempDir -Force | Out-Null
$TempRoot = Join-Path $TempDir "almaarefa-developer-workstation-kit"
New-Item -ItemType Directory -Path $TempRoot -Force | Out-Null

foreach ($File in $Files) {
    $Relative = $File.FullName.Substring($KitRoot.Length + 1)
    $Target = Join-Path $TempRoot $Relative
    New-Item -ItemType Directory -Path (Split-Path -Parent $Target) -Force | Out-Null
    Copy-Item -LiteralPath $File.FullName -Destination $Target -Force
}
Copy-Item -LiteralPath $ManifestPath -Destination (Join-Path $TempRoot "MANIFEST.json") -Force

Compress-Archive -Path $TempRoot -DestinationPath $ZipPath -Force
Remove-Item -LiteralPath $TempDir -Recurse -Force

$Hash = Get-FileHash -Algorithm SHA256 -LiteralPath $ZipPath
"$($Hash.Hash)  $(Split-Path -Leaf $ZipPath)" | Set-Content -LiteralPath $ChecksumPath -Encoding UTF8

Write-Host "ZIP: $ZipPath"
Write-Host "SHA256: $ChecksumPath"
Write-Host "Manifest: $ManifestPath"
Write-Host "No upload was performed."
