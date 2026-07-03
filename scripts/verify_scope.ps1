$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$SelfPath = $PSCommandPath
$ExecutableExtensions = @(".ps1", ".psm1", ".cmd", ".bat", ".sh")
$ExcludedDirectories = @(".git", "dist", "reports", "node_modules")

function Get-RelativePathSafe($Base, $Full) {
    $baseFull = (Resolve-Path $Base).Path.TrimEnd('\','/')
    $fullPath = (Resolve-Path $Full).Path

    if ($fullPath.StartsWith($baseFull, [StringComparison]::OrdinalIgnoreCase)) {
        return $fullPath.Substring($baseFull.Length).TrimStart('\','/')
    }

    return $fullPath
}

function Test-IsExcludedPath($Path) {
    $relative = Get-RelativePathSafe $Root $Path

    foreach ($dir in $ExcludedDirectories) {
        if ($relative -eq $dir) { return $true }
        if ($relative.StartsWith("$dir\", [StringComparison]::OrdinalIgnoreCase)) { return $true }
        if ($relative.StartsWith("$dir/", [StringComparison]::OrdinalIgnoreCase)) { return $true }
    }

    return $false
}

function Test-IsSafeLine($Line) {
    if ($null -eq $Line) { return $true }

    $trimmed = [string]$Line
    $trimmed = $trimmed.Trim()

    if ($trimmed.Length -eq 0) { return $true }
    if ($trimmed.StartsWith("#")) { return $true }
    if ($trimmed.StartsWith("::")) { return $true }
    if ($trimmed.StartsWith("REM ", [StringComparison]::OrdinalIgnoreCase)) { return $true }

    $safeWords = '(?i)\b(does\s+not|do\s+not|never|forbidden|not\s+install|not\s+touch|no\s+automatic|no\s+hidden|skipped|skip|لا\s+تثبت|لا\s+تلمس|لا\s+تشغل|لا\s+تنشر|لا\s+تتصل|لا\s+تعيد)\b'
    if ([regex]::IsMatch($trimmed, $safeWords)) { return $true }

    return $false
}

$dangerRules = @(
    @{ Code = "DJANGO_RUNSERVER"; Pattern = '(?i)\bmanage\.py\s+runserver\b' },
    @{ Code = "DJANGO_MIGRATE"; Pattern = '(?i)\bmanage\.py\s+migrate\b' },
    @{ Code = "DJANGO_MAKEMIGRATIONS"; Pattern = '(?i)\bmanage\.py\s+makemigrations\b' },
    @{ Code = "POSTGRES_SERVER_INSTALL"; Pattern = '(?i)\b(install|setup)\b.{0,80}\b(PostgreSQL\s+Server|postgresql-server)\b|\b(PostgreSQL\s+Server|postgresql-server)\b.{0,80}\b(install|setup)\b' },
    @{ Code = "DATABASE_RESTORE"; Pattern = '(?i)\b(database\s+restore|restore\b.{0,60}\bdatabase|pg_restore)\b' },
    @{ Code = "SERVICE_RESTART"; Pattern = '(?i)\b(systemctl\s+restart|service\s+\S+\s+restart)\b' },
    @{ Code = "ERP_DOCKER_COMPOSE_UP"; Pattern = '(?i)\bdocker(-|\s+)compose\s+up\b.{0,120}\b(almaarefa[-_ ]?erp|erp)\b' },
    @{ Code = "SECRETS_PRINTING"; Pattern = '(?i)\b(echo|printf|Write-Host|Write-Output)\b.{0,120}\b(secret|token|api[-_ ]?key)\b' },
    @{ Code = "API_KEY_REQUEST"; Pattern = '(?i)\b(Read-Host|PromptForCredential)\b.{0,120}\b(api[-_ ]?key|secret|token)\b' }
)

$files = Get-ChildItem -Path $Root -Recurse -File |
    Where-Object { $ExecutableExtensions -contains $_.Extension.ToLowerInvariant() } |
    Where-Object { $_.FullName -ne $SelfPath } |
    Where-Object { -not (Test-IsExcludedPath $_.FullName) }

$findings = @()

foreach ($file in $files) {
    $lines = Get-Content -Path $file.FullName

    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]

        if (Test-IsSafeLine $line) { continue }

        foreach ($rule in $dangerRules) {
            if ([regex]::IsMatch([string]$line, $rule.Pattern)) {
                $findings += [pscustomobject]@{
                    File = Get-RelativePathSafe $Root $file.FullName
                    Line = $i + 1
                    Rule = $rule.Code
                    Text = ([string]$line).Trim()
                }
            }
        }
    }
}

Write-Host "Almaarefa Developer Workstation Kit scope verification"
Write-Host "Scanned executable files only. Documentation-only warnings are not treated as failures."
Write-Host ""

if ($findings.Count -gt 0) {
    Write-Host "FAIL: dangerous executable actions were found."
    $findings | Format-Table File, Line, Rule, Text -AutoSize
    exit 1
}

Write-Host "PASS: no dangerous executable actions found."
exit 0
