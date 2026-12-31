# MediBook 360 — Technology Stack

## Platform & Runtime

| Layer | Technology | Version / Detail |
| :--- | :--- | :--- |
| Cloud Platform | Salesforce Platform | API Version `68.0` |
| Source Structure | Salesforce DX (SFDX) | `force-app/main/default` |
| CLI | `@salesforce/cli` (`sf`) | `2.159.7` |
| Runtime | Node.js | `v22.16.0` (system), `v26.13.0` (CLI-bundled) |
| Package Manager | npm | `10.9.2` |
| Version Control | Git | `2.53.0.windows.2` |

## Code Quality & Testing Tooling (Scaffolded)

The generated Salesforce DX template includes configuration files for future phases (no packages installed or code authored yet):

- **ESLint**: `eslint.config.js`
- **Prettier**: `.prettierrc`, `.prettierignore`
- **Jest**: `jest.config.js`
- **Husky**: `.husky/pre-commit`
- **VS Code**: `.vscode/extensions.json`, `.vscode/launch.json`, `.vscode/settings.json`
- **Salesforce Ignore Rules**: `.forceignore`

## Planned Salesforce Platform Technologies (Future Phases)

- Custom Objects & Metadata (Declarative Data Model)
- Apex Classes & Triggers (Server-side Business Logic)
- Lightning Web Components (UI Layer)
- Salesforce Flow (Automation Layer)
- Jest & Apex Test Suites (Automated Testing)
