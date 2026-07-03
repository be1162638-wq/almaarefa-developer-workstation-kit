# Usage

Version: `1.1.0`

Use this kit from the repository folder on the local Windows machine.

## Start Menu

```cmd
install.cmd
```

Available options:

1. Audit only
2. Install Core Developer Tools
3. Install Full Developer Tools
4. Update installed tools
5. Verify safety scope
6. Package release ZIP
7. Check latest GitHub release
8. Open GitHub download page
9. Exit

## Audit Only

Runs `scripts\audit_tools.ps1`.

The audit reports:

- Tool name
- Installed yes/no
- Path
- Version
- Notes

Reports are written to `reports/`, and a summary is copied to the Desktop.

## Install Core Developer Tools

Runs `scripts\install_core_tools.ps1`.

The core script:

- Uses `winget` only when it is available.
- Uses `npm.cmd` for `@openai/codex`.
- Does not change global PowerShell execution policy.
- Prints a PASS/FAIL summary.
- Does not install ERP, PostgreSQL Server, databases, or VPS components.

## Install Full Developer Tools

Runs `scripts\install_full_tools.ps1`.

The full script requires explicit confirmation for:

- Docker Desktop
- WSL
- Ubuntu for WSL
- Visual Studio Build Tools

It does not perform automatic reboot and does not make hidden Windows feature changes.

## Update Installed Tools

Runs `scripts\update_tools.ps1`.

The update script asks before:

- `winget upgrade --all`
- `npm.cmd update -g @openai/codex`

It does not touch ERP, VPS, or databases.

## Verify Safety Scope

Runs `scripts\verify_scope.ps1`.

The verifier fails on dangerous executable actions such as ERP installation, Django server or migration commands, PostgreSQL Server installation, database restore, VPS deploy, service restart, ERP docker compose startup, secrets printing, or API key requests.

Documentation-only warnings are not failures.

## Package Release ZIP

Runs `scripts\package_release.ps1`.

Expected local outputs:

- `dist/almaarefa-developer-workstation-kit_v1.1.0.zip`
- `dist/almaarefa-developer-workstation-kit_v1.1.0.sha256.txt`
- `dist/MANIFEST_v1.1.0.json`

The script does not upload or publish.

## Check Latest Release

Run:

```cmd
check_latest.cmd
```

The checker reads local `VERSION`, checks the latest GitHub release for `be1162638-wq/almaarefa-developer-workstation-kit`, and shows the current version, latest version, release URL, and ZIP URL. It can download the ZIP to Downloads only after confirmation.
