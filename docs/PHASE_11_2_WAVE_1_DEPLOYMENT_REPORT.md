# MediBook 360 — Phase 11.2 Wave 1 FLS Deployment Report

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**API Version:** `68.0`  
**Git Branch:** `phase-11-2-security-remediation`  
**Starting Commit:** `c119d2f`  
**Status:** **SUCCEEDED — WAVE 1 FLS ONLY**

---

## 1. Pre-Deployment Verification

- Org identity verified via `sf org display --target-org MediBook360Org`: Org ID **`00DgK00000l2sinUAA`**, status `Connected`, API `68.0`.
- Branch verified: `phase-11-2-security-remediation` at `c119d2f`, clean working tree prior to editing.
- `git diff --stat` confirmed **strictly 4 files changed, 90 lines added (+), 0 deletions (-)** — exactly 18 `<fieldPermissions>` XML blocks (5 lines each), zero removals, zero CRUD or `viewAllFields` edits.

---

## 2. Files Modified (4 Approved Permission Sets Only)

1. `force-app/main/default/permissionsets/MediBook_Hospital_Administrator.permissionset-meta.xml` (+6 rows / +30 lines)
2. `force-app/main/default/permissionsets/MediBook_Receptionist.permissionset-meta.xml` (+3 rows / +15 lines)
3. `force-app/main/default/permissionsets/MediBook_Doctor.permissionset-meta.xml` (+3 rows / +15 lines)
4. `force-app/main/default/permissionsets/MediBook_Billing_Staff.permissionset-meta.xml` (+6 rows / +30 lines)

---

## 3. Exact Deployment Evidence

| Stage | Deploy ID | Components | Test Outcome | Elapsed | Status |
|---|---|---|---|---|---|
| **Dry-Run Validation** | **`0AfgK00000gZ6YdSAK`** | 4 / 4 (100%) — PermissionSets only | 29 / 29 passed (0 failed) | 20.69s | **Succeeded** |
| **Production Deploy** | **`0AfgK00000gZ7OESA0`** | 4 / 4 (100%) — PermissionSets only | 29 / 29 passed (0 failed) | 22.75s | **Succeeded** |

*(No extra components, no destructive changes, no permission removals.)*

---

## 4. Exact 18 Deployed `<fieldPermissions>` Rows

| # | Permission Set | Field | Read | Edit |
|---|---|---|---|---|
| 1 | `MediBook_Hospital_Administrator` | `Appointment__c.Appointment_Code__c` | `true` | `true` |
| 2 | `MediBook_Hospital_Administrator` | `Appointment__c.Hospital__c` | `true` | `true` |
| 3 | `MediBook_Hospital_Administrator` | `Appointment__c.Department__c` | `true` | `true` |
| 4 | `MediBook_Hospital_Administrator` | `Invoice__c.Invoice_Number__c` | `true` | `true` |
| 5 | `MediBook_Hospital_Administrator` | `Invoice_Line__c.Line_Item_Code__c` | `true` | `true` |
| 6 | `MediBook_Hospital_Administrator` | `Payment__c.Status__c` | `true` | `true` |
| 7 | `MediBook_Receptionist` | `Appointment__c.Appointment_Code__c` | `true` | `false` |
| 8 | `MediBook_Receptionist` | `Appointment__c.Hospital__c` | `true` | `true` |
| 9 | `MediBook_Receptionist` | `Appointment__c.Department__c` | `true` | `true` |
| 10 | `MediBook_Doctor` | `Appointment__c.Appointment_Code__c` | `true` | `false` |
| 11 | `MediBook_Doctor` | `Appointment__c.Hospital__c` | `true` | `false` |
| 12 | `MediBook_Doctor` | `Appointment__c.Department__c` | `true` | `false` |
| 13 | `MediBook_Billing_Staff` | `Appointment__c.Appointment_Code__c` | `true` | `false` |
| 14 | `MediBook_Billing_Staff` | `Appointment__c.Hospital__c` | `true` | `false` |
| 15 | `MediBook_Billing_Staff` | `Appointment__c.Department__c` | `true` | `false` |
| 16 | `MediBook_Billing_Staff` | `Invoice__c.Invoice_Number__c` | `true` | `true` |
| 17 | `MediBook_Billing_Staff` | `Invoice_Line__c.Line_Item_Code__c` | `true` | `true` |
| 18 | `MediBook_Billing_Staff` | `Payment__c.Status__c` | `true` | `true` |

---

## 5. Out-of-Scope Items Preserved Untouched

- OWD settings: **Unchanged**
- Sharing rules & Apex managed sharing: **Unchanged**
- Profiles, Roles & Public Groups: **Unchanged**
- `Doctor__c.User__c`: **Unchanged** (`0/20`)
- `PermissionSetAssignment`: **Unchanged** (`0` records on the 4 MediBook Permission Sets)
- Production records: **Unchanged** (`Appointment__c`: `0`)
- GitHub push: **None**
