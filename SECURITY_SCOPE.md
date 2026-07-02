# Security Scope

Allowed scope:

- Developer tools audit.
- Developer tools installation.
- Developer tools update.
- Local report generation.
- Local ZIP packaging.
- Optional manual GitHub Release publishing for this kit only.

Forbidden scope:

- Almaarefa ERP install or runtime.
- ERP commands.
- Database restore, backup, migration, or sync.
- VPS deploy or production service control.
- Secrets printing or API key requests.

Run:

```cmd
verify_scope.cmd
```

before reviewing or packaging changes.
