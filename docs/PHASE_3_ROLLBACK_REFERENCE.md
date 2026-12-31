# MediBook 360 — Phase 3 Rollback Reference

## Recovery Assets

- **Git Branch:** `phase-3-option-a-deployment`
- **Metadata Snapshot Directory:** `C:\SalesforceProjects\medibook-360\recovery-snapshot`
- **Scope of Snapshot:** Metadata XML only (zero patient data / zero PII).
- **Important Limitation:** A Git metadata snapshot is **not** a full Salesforce data backup. All deployments in Option A are strictly **additive** and **non-destructive**, preserving all 42 existing records.

## Additive Rollback Procedure

1. Do **not** deploy `destructiveChanges.xml`.
2. If any batch fails validation, stop immediately and fix the XML before deploying.
3. If a batch fails mid-deployment, Salesforce rolls back the atomic deployment automatically.
4. For any post-deployment issue on a newly added optional component, prefer corrective additive updates (e.g., deactivate a validation rule or adjust FLS) rather than deleting metadata or sacrificing records.
5. For any security regression, halt subsequent batches immediately and report the exact remediation required.
