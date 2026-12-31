# MediBook 360 — Phase 11.2.1: Final Security Change Approval Package

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Branch / Baseline Commit:** `phase-11-2-security-remediation` / `52048f4`  
**Approval Gate:** **AWAITING EXPLICIT USER APPROVAL — ZERO LIVE CHANGES MADE**

---

## 1. Executive Summary

Phase 11.2.1 refined the security change plan from Phase 11.2 into an approval-ready, least-privilege package **without modifying any live Salesforce metadata, Permission Sets, OWD, roles, groups, sharing rules, or records**.

| Workstream | Current Decision | Status | Ready to Deploy? |
|---|---|---|---|
| **FLS on 6 Pending Fields** (18 `<fieldPermissions>` rows across 4 PermSets) | Approved in principle; refined field-by-field | Exact XML prepared in `PHASE_11_2_1_FIELD_PERMISSION_MATRIX.md` | **Yes — awaiting explicit go-ahead** |
| **Doctor–User Mapping (`Doctor__c.User__c`)** | Deferred until named users exist | Mapping & uniqueness plan prepared | **No** (`0/20` real users provisioned) |
| **Role Hierarchy, Public Groups & Apex Managed Sharing** | Deferred | Target architecture & leakage analysis prepared | **No** (deferred) |
| **OWD Hardening** | **Not approved** | Full 12-object reassessment incl. `Hospital__c`/`Doctor__c` field review prepared | **No** (not approved) |

---

## 2. Exact Proposed Metadata Changes (Wave 1 — FLS Only)

Only the 4 existing Permission Set files would be updated (additive `<fieldPermissions>` only; zero removals, zero CRUD changes, zero `viewAllFields` changes):

1. `force-app/main/default/permissionsets/MediBook_Hospital_Administrator.permissionset-meta.xml` — add **6** `<fieldPermissions>` (`R/E` on all 6 fields).
2. `force-app/main/default/permissionsets/MediBook_Receptionist.permissionset-meta.xml` — add **3** `<fieldPermissions>` (`Appointment_Code__c`: **R**; `Hospital__c`: **R/E**; `Department__c`: **R/E**).
3. `force-app/main/default/permissionsets/MediBook_Doctor.permissionset-meta.xml` — add **3** `<fieldPermissions>` (`Appointment_Code__c`, `Hospital__c`, `Department__c`: **R**).
4. `force-app/main/default/permissionsets/MediBook_Billing_Staff.permissionset-meta.xml` — add **6** `<fieldPermissions>` (`Appointment_Code__c`, `Hospital__c`, `Department__c`: **R**; `Invoice_Number__c`, `Line_Item_Code__c`, `Payment__c.Status__c`: **R/E**).

*(Full verbatim XML snippets are in `docs/PHASE_11_2_1_FIELD_PERMISSION_MATRIX.md` Section 4.)*

**No other metadata is included in Wave 1:**
- 0 Custom Objects / Fields changed
- 0 OWD changes
- 0 Role Hierarchy / Public Group / Sharing Rule changes
- 0 Apex / Flow / LWC changes
- 0 Production records touched

---

## 3. Proposed Execution Order (After Approval)

1. Verify org identity (`sf org display --target-org MediBook360Org` → `00DgK00000l2sinUAA`) and clean Git working tree on `phase-11-2-security-remediation`.
2. Update the 4 Permission Set XMLs with the exact 18 approved `<fieldPermissions>` entries.
3. Run dry-run deployment validation (`sf project deploy start --dry-run --target-org MediBook360Org --source-dir force-app/main/default/permissionsets --test-level RunLocalTests`).
4. Confirm 0 errors and all 29+ existing Apex tests pass.
5. Execute production deployment (`sf project deploy start --target-org MediBook360Org --source-dir force-app/main/default/permissionsets --test-level RunLocalTests`).
6. Query `FieldPermissions` via read-only SOQL to confirm exactly 18 new rows exist with expected `PermissionsRead` / `PermissionsEdit` flags.
7. Optionally add persona FLS describe assertions (from `PHASE_11_2_1_SECURITY_TEST_DESIGN.md`) in a follow-up test commit.

---

## 4. Rollback Plan

Because Wave 1 is purely additive `<fieldPermissions>` on 4 Permission Sets:
- Revert the 4 XML files in Git to commit `52048f4` (`git checkout 52048f4 -- force-app/main/default/permissionsets`).
- Re-deploy `force-app/main/default/permissionsets` to `MediBook360Org` (note: to remove previously deployed `<fieldPermissions>` from a Permission Set via Metadata API, deploy explicit `<readable>false</readable><editable>false</editable>` entries or remove them via Setup/API).
- Zero data loss risk — no records, schemas, or OWDs are altered.

---

## 5. Companion Phase 11.2.1 Deliverables

- [PHASE_11_2_1_FIELD_PERMISSION_MATRIX.md](./PHASE_11_2_1_FIELD_PERMISSION_MATRIX.md)
- [PHASE_11_2_1_DOCTOR_USER_MAPPING_PLAN.md](./PHASE_11_2_1_DOCTOR_USER_MAPPING_PLAN.md)
- [PHASE_11_2_1_SHARING_ARCHITECTURE.md](./PHASE_11_2_1_SHARING_ARCHITECTURE.md)
- [PHASE_11_2_1_OWD_REASSESSMENT.md](./PHASE_11_2_1_OWD_REASSESSMENT.md)
- [PHASE_11_2_1_SECURITY_TEST_DESIGN.md](./PHASE_11_2_1_SECURITY_TEST_DESIGN.md)
- [PHASE_11_2_1_FINAL_CHANGE_APPROVAL_PACKAGE.md](./PHASE_11_2_1_FINAL_CHANGE_APPROVAL_PACKAGE.md)

---

## 6. Explicit Approval Request

Please reply to confirm one of the following:
1. **Approve Wave 1 FLS deployment** as specified above (18 `<fieldPermissions>` rows across the 4 Permission Sets — dry-run first, then deploy).
2. **Request edits** to any cell in the FLS matrix (e.g., hide `Appointment_Code__c` from `MediBook_Doctor` instead of granting Read).
3. **Hold / defer** deployment.
