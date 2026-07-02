# Almaarefa Developer Workstation Kit

Standalone Windows developer workstation tools kit.

This kit is a reusable software tools bag for Windows development laptops. It prepares scripts to audit, install, update, verify, package, and optionally publish developer tooling.

It is not part of Almaarefa ERP. It does not install Almaarefa ERP. It does not run ERP commands. It does not touch databases, VPS servers, production settings, or secrets.

## Main Actions

- Audit installed developer tools.
- Install core developer tools.
- Install full developer tools.
- Update installed developer tools.
- Verify that the kit scope does not include forbidden ERP/database/VPS actions.
- Package the kit as a local ZIP.
- Optionally publish the ZIP to GitHub Releases manually later.

## Start

Run:

```cmd
install.cmd
```

The menu keeps output visible and pauses after every action.

## Safety

The kit is tools-only. It must never install, run, deploy, sync, migrate, restore, or connect to Almaarefa ERP or any database.
