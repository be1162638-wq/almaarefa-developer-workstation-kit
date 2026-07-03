Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$ReportsDir = Join-Path $Root "reports"
New-Item -ItemType Directory -Path $ReportsDir -Force | Out-Null

$Stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$CsvPath = Join-Path $ReportsDir "audit_tools_$Stamp.csv"
$TextPath = Join-Path $ReportsDir "audit_tools_$Stamp.txt"
$DesktopSummaryPath = Join-Path ([Environment]::GetFolderPath("DesktopDirectory")) "almaarefa_workstation_audit_summary.txt"

function Invoke-VersionCommand {
    param(
        [Parameter(Mandatory = $true)][string]$Command,
        [string[]]$Arguments = @()
    )

    try {
        $output = & $Command @Arguments 2>&1
        if ($LASTEXITCODE -ne 0 -and $null -ne $LASTEXITCODE) {
            return "version check failed: $($output -join ' ')"
        }
        return (($output | Select-Object -First 1) -as [string]).Trim()
    }
    catch {
        return "version check failed: $($_.Exception.Message)"
    }
}

function Test-Tool {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$Command,
        [string[]]$VersionArgs = @("--version"),
        [string]$Notes = ""
    )

    $cmd = Get-Command $Command -ErrorAction SilentlyContinue
    if ($null -eq $cmd) {
        [pscustomobject]@{
            ToolName = $Name
            Installed = "No"
            Path = ""
            Version = ""
            Notes = if ($Notes) { $Notes } else { "Not found on PATH." }
        }
        return
    }

    [pscustomobject]@{
        ToolName = $Name
        Installed = "Yes"
        Path = $cmd.Source
        Version = Invoke-VersionCommand -Command $cmd.Source -Arguments $VersionArgs
        Notes = $Notes
    }
}

$tools = @(
    @{ Name = "Git"; Command = "git.exe"; Args = @("--version"); Notes = "Core source control tool." },
    @{ Name = "GitHub CLI"; Command = "gh.exe"; Args = @("--version"); Notes = "Optional GitHub helper. This audit does not publish." },
    @{ Name = "Visual Studio Code"; Command = "code.cmd"; Args = @("--version"); Notes = "Editor command line launcher." },
    @{ Name = "Node.js"; Command = "node.exe"; Args = @("--version"); Notes = "Required before npm-based tools." },
    @{ Name = "npm"; Command = "npm.cmd"; Args = @("--version"); Notes = "Checked through npm.cmd to avoid PowerShell policy issues." },
    @{ Name = "OpenAI Codex"; Command = "codex.cmd"; Args = @("--version"); Notes = "Checked through codex.cmd to avoid PowerShell policy issues." },
    @{ Name = "Python"; Command = "python.exe"; Args = @("--version"); Notes = "General developer scripting runtime." },
    @{ Name = "Docker"; Command = "docker.exe"; Args = @("--version"); Notes = "Optional full workstation tool." },
    @{ Name = "WSL"; Command = "wsl.exe"; Args = @("--version"); Notes = "Optional full workstation tool." }
)

$results = foreach ($tool in $tools) {
    Test-Tool -Name $tool.Name -Command $tool.Command -VersionArgs $tool.Args -Notes $tool.Notes
}

$results | Export-Csv -NoTypeInformation -Encoding UTF8 -Path $CsvPath

$installedCount = ($results | Where-Object { $_.Installed -eq "Yes" }).Count
$missingCount = ($results | Where-Object { $_.Installed -ne "Yes" }).Count

$summary = @()
$summary += "Almaarefa Developer Workstation Kit audit"
$summary += "Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
$summary += "Installed: $installedCount"
$summary += "Missing: $missingCount"
$summary += "Report CSV: $CsvPath"
$summary += ""
$summary += ($results | Format-Table ToolName, Installed, Path, Version, Notes -AutoSize | Out-String)
$summary += ""
$summary += "Scope note: this audit only checks workstation developer tools. It does not install Almaarefa ERP, PostgreSQL Server, databases, or VPS components."

$summaryText = $summary -join [Environment]::NewLine
Set-Content -Path $TextPath -Value $summaryText -Encoding UTF8
Set-Content -Path $DesktopSummaryPath -Value $summaryText -Encoding UTF8

Write-Host $summaryText
Write-Host ""
Write-Host "Audit report written to: $TextPath"
Write-Host "Desktop summary copied to: $DesktopSummaryPath"
