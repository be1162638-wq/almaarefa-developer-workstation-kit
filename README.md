# Almaarefa Developer Workstation Kit

Version: `1.1.0`

This kit prepares or audits a Windows developer workstation for general development tools used around Almaarefa work. It is intentionally local-only.

## What It Does

- Audits common developer tools.
- Installs core workstation tools when the user chooses that menu option.
- Installs optional heavier tools only after explicit confirmation.
- Updates installed workstation tools only after confirmation.
- Verifies that kit scripts stay inside the allowed safety scope.
- Packages a local release ZIP under `dist/`.
- Checks the latest GitHub release without auto-installing anything.

## What It Never Does

- It does not install Almaarefa ERP.
- It does not run ERP servers.
- It does not run migrations.
- It does not install PostgreSQL Server.
- It does not restore databases.
- It does not deploy to a VPS.
- It does not restart system services.
- It does not print secrets or request API keys.
- It does not publish GitHub releases.

## Menu

Run:

```cmd
install.cmd
```

Menu options:

1. Audit only
2. Install Core Developer Tools
3. Install Full Developer Tools
4. Update installed tools
5. Verify safety scope
6. Package release ZIP
7. Check latest GitHub release
8. Open GitHub download page
9. Exit

## Safe Local Release Package

To create a local ZIP only:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\package_release.ps1
```

Expected outputs:

- `dist/almaarefa-developer-workstation-kit_v1.1.0.zip`
- `dist/almaarefa-developer-workstation-kit_v1.1.0.sha256.txt`
- `dist/MANIFEST_v1.1.0.json`

The package script does not upload or publish.

## Verify Scope

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File scripts\verify_scope.ps1
```

The verifier scans executable kit files for dangerous operational actions and ignores documentation-only warnings.
