$ErrorActionPreference = "Continue"
$KitRoot = Split-Path -Parent $PSScriptRoot
$ReportsDir = Join-Path $KitRoot "reports"
New-Item -ItemType Directory -Path $ReportsDir -Force | Out-Null

$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$ReportPath = Join-Path $ReportsDir "tools_audit_$Timestamp.json"
$SummaryPath = Join-Path $ReportsDir "tools_audit_$Timestamp.txt"
$DesktopSummary = Join-Path ([Environment]::GetFolderPath("Desktop")) "almaarefa_developer_tools_audit_$Timestamp.txt"

$Checks = @(
    @{Name="winget"; Command="winget"; Args="--version"},
    @{Name="git"; Command="git"; Args="--version"},
    @{Name="git-lfs"; Command="git-lfs"; Args="version"},
    @{Name="code"; Command="code"; Args="--version"},
    @{Name="python"; Command="python"; Args="--version"},
    @{Name="py"; Command="py"; Args="--version"},
    @{Name="node"; Command="node"; Args="--version"},
    @{Name="npm"; Command="npm"; Args="--version"},
    @{Name="gh"; Command="gh"; Args="--version"},
    @{Name="codex"; Command="codex"; Args="--version"},
    @{Name="wt"; Command="wt"; Args="--version"},
    @{Name="pwsh"; Command="pwsh"; Args="--version"},
    @{Name="7z"; Command="7z"; Args=""},
    @{Name="notepad++"; Command="notepad++"; Args=""},
    @{Name="curl"; Command="curl"; Args="--version"},
    @{Name="ssh"; Command="ssh"; Args="-V"},
    @{Name="scp"; Command="scp"; Args=""},
    @{Name="docker"; Command="docker"; Args="--version"},
    @{Name="wsl"; Command="wsl"; Args="--status"},
    @{Name="winscp"; Command="winscp"; Args="/help"},
    @{Name="dbeaver"; Command="dbeaver"; Args=""},
    @{Name="sqlitebrowser"; Command="sqlitebrowser"; Args="--version"},
    @{Name="postman"; Command="postman"; Args="--version"},
    @{Name="bruno"; Command="bruno"; Args="--version"}
)

function Get-ToolStatus {
    param([hashtable]$Check)
    $CommandInfo = Get-Command $Check.Command -ErrorAction SilentlyContinue
    $Version = $null
    if ($CommandInfo) {
        try {
            if ([string]::IsNullOrWhiteSpace($Check.Args)) {
                $Version = "found"
            } else {
                $Parts = $Check.Args -split " "
                $Version = (& $Check.Command @Parts 2>&1 | Select-Object -First 3) -join " | "
            }
        } catch {
            $Version = "found, version check failed: $($_.Exception.Message)"
        }
    }
    [ordered]@{
        name = $Check.Name
        command = $Check.Command
        found = [bool]$CommandInfo
        path = if ($CommandInfo) { $CommandInfo.Source } else { $null }
        version = $Version
    }
}

$Results = foreach ($Check in $Checks) { Get-ToolStatus -Check $Check }
$Report = [ordered]@{
    phase = "AUDIT_DEVELOPER_WORKSTATION_TOOLS"
    generated_at = (Get-Date).ToString("o")
    read_only = $true
    erp_touched = $false
    database_touched = $false
    vps_touched = $false
    tools = $Results
}

$Report | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $ReportPath -Encoding UTF8

$Lines = @()
$Lines += "Almaarefa Developer Workstation Tool Audit"
$Lines += "Generated: $($Report.generated_at)"
$Lines += "Read-only: true"
$Lines += ""
foreach ($Item in $Results) {
    $Status = if ($Item.found) { "FOUND" } else { "MISSING" }
    $Lines += "[$Status] $($Item.name) - $($Item.path)"
}
$Lines += ""
$Lines += "No ERP command was run."
$Lines += "No database command was run."
$Lines += "No VPS command was run."
$Lines | Set-Content -LiteralPath $SummaryPath -Encoding UTF8
Copy-Item -LiteralPath $SummaryPath -Destination $DesktopSummary -Force

Write-Host "Audit report: $ReportPath"
Write-Host "Summary: $SummaryPath"
Write-Host "Desktop summary: $DesktopSummary"
