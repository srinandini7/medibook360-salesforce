# MediBook 360 — Phase 11.2 Pre-Wave 4: Doctor Identity & Data Security Audit

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`

---

## 1. Wave 2A Guardrail Verification

| Component | Verified Live State | Evidence |
|---|---|---|
| `Doctor__c.User__c` | Lookup to `User`, `required=false`, `deleteConstraint=SetNull`, `trackHistory=true` | Local metadata + deployed in `0AfgK00000gZUpRSAW` |
| `Doctor__c.User_Id_Key__c` | `Text(18)`, `unique=true`, `caseSensitive=true`, `externalId=false`, zero FLS (hidden internal key) | Local metadata + `DUPLICATE_VALUE` tests passing |
| `Doctor_Before_Save_User_Key` | `RecordBeforeSave` Flow on `Doctor__c` (`CreateAndUpdate`), **v1 `Active`** | Live Tooling API `FlowDefinition` |
| `Doctor_User_Must_Be_Active` | Validation rule on `Doctor__c`, **`Active = true`** | Live Tooling API `ValidationRule` |

---

## 2. Live `Doctor__c` Mapping Audit

| Metric | Live Value |
|---|---|
| Total `Doctor__c` records | **`20`** |
| Mapped (`User__c != NULL`) | **`0`** |
| Unmapped (`User__c == NULL`) | **`20`** |
| Duplicate mapping keys | **`0`** (all null; enforced by DB unique index) |
| Inactive mapped users | **`0`** |

**Confirmed behaviors (verified via `@IsTest` `DoctorIdentityGuardrailsTest`):**
- Blank `User__c` allows multiple unmapped records.
- Active assignment locks `User_Id_Key__c`; duplicate raises `DUPLICATE_VALUE`.
- Reassignment releases old key and locks new key; clearing releases key.
- New/reassigned inactive `User` is rejected; unrelated admin edits (`Active__c = false`) and unmapping (`User__c = null`) succeed.
- Bulk 20-record insert/update succeeds.

**Limitation (distinguished from verified behavior):**
- Multi-transaction concurrent race testing cannot run inside a single synchronous `@IsTest` transaction; uniqueness relies on Salesforce's atomic commit-time unique index on `User_Id_Key__c`.
- `Doctor__c.User_Id_Key__c` has **no FLS granted**, so direct SOQL/UI inspection of the key value is intentionally blocked (only admins with future approved Read FLS could inspect it directly).
