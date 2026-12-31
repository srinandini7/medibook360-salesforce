# MediBook 360 — Environment Setup

## Local Machine Tooling

All versions below were verified directly on the local Windows environment:

| Tool | Version | Notes |
| :--- | :--- | :--- |
| Operating System | Windows | PowerShell 5.1 shell |
| Workspace Root | `C:\SalesforceProjects` | Project at `C:\SalesforceProjects\medibook-360` |
| Salesforce CLI (`sf`) | `2.159.7` (`win32-x64`, `node-v26.13.0`) | Update available to `2.162.7` |
| Salesforce CLI Plugins | None installed | Default JIT plugins available only |
| Git | `2.53.0.windows.2` | Local repo initialized in `medibook-360` |
| Node.js | `v22.16.0` | Available in PATH |
| npm | `10.9.2` | Bundled with Node.js |

## Salesforce Org Configuration

| Field | Value |
| :--- | :--- |
| Alias | `MediBook360Org` |
| Org ID | `00DgK00000l2sinUAA` |
| Username | `23x31a6771siiet.3e67e6b4c5d6@agentforce.com` |
| Instance URL | `https://orgfarm-d23294b7f1-dev-ed.develop.my.salesforce.com` |
| API Version | `68.0` |
| Status | `Connected` |
| Default Target Org | Yes (`target-org = MediBook360Org`, global config) |

> **Security Note:** No authentication secrets (access tokens, refresh tokens, or SFDX Auth URLs) are stored or documented in this repository.

## Inactive / Excluded Orgs

- `creative-fox-20nunf-dev-ed` (`00DQy000012NhpKMAS`) has an expired access/refresh token and must **not** be used.

## CLI Notes (Salesforce CLI v2)

- Setting the default org uses `sf config set target-org=MediBook360Org --global` (the older/non-existent `sf org set default` syntax is not valid in `@salesforce/cli/2.159.7`).
- `sf project list` is not a standalone command in `@salesforce/cli/2.159.7`; use `sf project list ignored` to inspect forceignored paths inside local package directories.
