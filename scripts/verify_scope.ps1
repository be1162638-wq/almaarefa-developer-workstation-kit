$ErrorActionPreference = "Stop"
$KitRoot = Split-Path -Parent $PSScriptRoot
$ReportsDir = Join-Path $KitRoot "reports"
New-Item -ItemType Directory -Path $ReportsDir -Force | Out-Null
$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$ReportPath = Join-Path $ReportsDir "scope_verify_$Timestamp.json"

$ExecutableExtensions = @(".ps1", ".cmd", ".bat")
$DocumentationExtensions = @(".md", ".txt")

$ForbiddenExecutablePatterns = @(
    "manage\.py\s+runserver",
    "manage\.py\s+migrate",
    "makemigrations",
    "collectstatic",
    "PostgreSQL.*install",
    "pg_restore",
    "pg_dump",
    "database\s+restore",
    "database\s+backup",
    "VPS\s+deploy",
    "SSH\s+deploy",
    "sync\s+engine",
    "recovery\s+engine",
    "WarehouseStock",
    "InventoryLedger",
    "GeneralLedgerEntry",
    "git\s+clone\s+.*Almaarefa",
    "systemctl",
    "service\s+restart",
    "gunicorn",
    "nginx",
    "docker\s+compose\s+up.*ERP",
    "print.*secret",
    "api\s*key.*request"
)

$ExecutableFiles = Get-ChildItem -LiteralPath $KitRoot -Recurse -File |
    Where-Object { $ExecutableExtensions -contains $_.Extension.ToLowerInvariant() }

$DocumentationFiles = Get-ChildItem -LiteralPath $KitRoot -Recurse -File |
    Where-Object { $DocumentationExtensions -contains $_.Extension.ToLowerInvariant() }

$Findings = @()
foreach ($File in $ExecutableFiles) {
    if ($File.Name -eq "verify_scope.ps1") {
        continue
    }
    $Text = Get-Content -LiteralPath $File.FullName -Raw
    foreach ($Pattern in $ForbiddenExecutablePatterns) {
        if ($Text -match $Pattern) {
            $Findings += [ordered]@{
                file = $File.FullName.Substring($KitRoot.Length + 1)
                pattern = $Pattern
                type = "executable"
            }
        }
    }
}

$DocMentions = @()
foreach ($File in $DocumentationFiles) {
    $Text = Get-Content -LiteralPath $File.FullName -Raw
    foreach ($Pattern in $ForbiddenExecutablePatterns) {
        if ($Text -match $Pattern) {
            $DocMentions += [ordered]@{
                file = $File.FullName.Substring($KitRoot.Length + 1)
                pattern = $Pattern
                type = "documentation_reference_only"
            }
        }
    }
}

$Status = if ($Findings.Count -eq 0) { "PASS" } else { "FAIL" }
$Report = [ordered]@{
    phase = "VERIFY_DEVELOPER_WORKSTATION_KIT_SCOPE"
    generated_at = (Get-Date).ToString("o")
    status = $Status
    executable_findings = $Findings
    documentation_mentions = $DocMentions
    docs_do_not_fail_scope = $true
    erp_touched = $false
    database_touched = $false
    vps_touched = $false
}

$Report | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $ReportPath -Encoding UTF8

Write-Host "SCOPE VERIFY: $Status"
Write-Host "Report: $ReportPath"
if ($Status -ne "PASS") {
    exit 2
}
