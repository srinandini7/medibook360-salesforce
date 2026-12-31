# MediBook 360 — Architecture Overview

## Current Repository Structure (Phase 1)

```text
C:\SalesforceProjects\medibook-360
├── .husky/
│   └── pre-commit
├── .vscode/
│   ├── extensions.json
│   ├── launch.json
│   └── settings.json
├── config/
│   └── project-scratch-def.json
├── docs/
│   ├── ARCHITECTURE_OVERVIEW.md
│   ├── ENVIRONMENT_SETUP.md
│   ├── PHASE_1_COMPLETION_REPORT.md
│   ├── PHASE_TRACKER.md
│   ├── PROJECT_OVERVIEW.md
│   └── TECHNOLOGY_STACK.md
├── force-app/
│   └── main/
│       └── default/          # Empty in Phase 1 (no metadata created or deployed)
├── scripts/
│   ├── apex/
│   │   └── hello.apex
│   └── soql/
│       └── account.soql
├── .forceignore
├── .gitignore
├── .prettierignore
├── .prettierrc
├── eslint.config.js
├── jest.config.js
├── package.json
├── README.md
└── sfdx-project.json
```

## `sfdx-project.json` Configuration

- **Package Directory**: `force-app` (default package directory)
- **Project Name**: `medibook-360`
- **Namespace**: `""` (unmanaged)
- **Login URL**: `https://login.salesforce.com`
- **Source API Version**: `68.0` (aligned with `MediBook360Org`)

## Target Layered Architecture (Future Phases)

```mermaid
flowchart TD
    UI["Presentation Layer (LWC / Lightning App Pages)"]
    AUTO["Automation Layer (Salesforce Flows)"]
    LOGIC["Service & Domain Layer (Apex Classes / Triggers)"]
    DATA["Data Layer (Custom Objects, Fields & Relationships)"]
    ORG["Target Org: MediBook360Org (API v68.0)"]

    UI --> LOGIC
    UI --> AUTO
    AUTO --> LOGIC
    LOGIC --> DATA
    DATA --> ORG
```

> **Note:** No custom objects, Apex classes, triggers, LWCs, or Flows have been created or deployed in Phase 1.
