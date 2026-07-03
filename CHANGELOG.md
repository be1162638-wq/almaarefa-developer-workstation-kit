# Changelog

## v1.1.0

Local-only safety upgrade for the Almaarefa Developer Workstation Kit.

### Added

- `VERSION` file with `1.1.0`.
- `check_latest.cmd` and `scripts/check_latest_release.ps1` to compare the local version with the latest GitHub release.
- Local release packaging outputs:
  - `dist/almaarefa-developer-workstation-kit_v1.1.0.zip`
  - `dist/almaarefa-developer-workstation-kit_v1.1.0.sha256.txt`
  - `dist/MANIFEST_v1.1.0.json`
- Arabic documentation:
  - `docs/SELF_UPDATE_AR.md`
  - `docs/NEW_LAPTOP_QUICK_START_AR.md`
  - `docs/WHAT_THIS_KIT_NEVER_DOES_AR.md`

### Changed

- Expanded `install.cmd` to a nine-option menu for audit, install, update, verification, packaging, release checking, download page access, and exit.
- Improved audit reporting with tool name, installed status, path, version, and notes.
- Audit checks use `npm.cmd` and `codex.cmd` to avoid PowerShell `.ps1` policy issues.
- Core install script uses `winget` only when available and `npm.cmd` for `@openai/codex`.
- Full install script requires explicit confirmation for Docker Desktop, WSL, Ubuntu for WSL, and Visual Studio Build Tools.
- Update script requires confirmation before `winget upgrade` and before `npm.cmd update -g @openai/codex`.
- Scope verification now scans executable scripts for dangerous operational actions while ignoring documentation-only warnings.

### Safety

- No GitHub publishing is performed by the package script.
- No VPS, ERP, or database action is part of this kit.
- No automatic reboot is performed.
- No global PowerShell execution policy change is made.

## v1.0.0

- Initial local developer workstation kit.
