# MediBook 360 — Phase 11.2 Wave 3: OWD Impact Assessment

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Branch / Baseline Commit:** `phase-11-2-security-remediation` / `40c9ab9`  
**Status:** **PRE-DEPLOYMENT AUDIT & IMPACT ASSESSMENT**

---

## 1. Current vs. Proposed OWD (All 12 MediBook Objects)

| Object | Live Internal OWD | Live External OWD | Wave 3 Action | Rationale |
|---|---|---|---|---|
| `Appointment__c` | `ReadWrite` | `Private` | **→ `Private`** | Core clinical/scheduling isolation; prerequisite for Wave 4 `Appointment__Share`. |
| `Consultation_Note__c` | `ReadWrite` | `Private` | **→ `Private`** | Sensitive clinical notes; prerequisite for Wave 4 `Consultation_Note__Share`. |
| `Invoice__c` | `ReadWrite` | `Private` | **→ `Private`** | Financial confidentiality; restricts invoices to owner/Admin until Billing sharing rules are approved. |
| `Contact` (Patient) | `ReadWrite` *(metadata: `ControlledByParent` via `Account`)* | `Private` | **→ `Private`** | Patient PII/PHI protection (`Allergies__c`, DOB, phone). Decouples `Contact` from `Account` (`ReadWrite`) without altering standard CRM `Account` OWD. |
| `Payment__c` | `Private` | `Private` | **Preserve `Private`** | Already hardened. |
| `Lab_Order__c` | `ControlledByParent` | `ControlledByParent` | **Preserve** | Automatically inherits `Private` access from parent `Appointment__c`. |
| `Invoice_Line__c` | `ControlledByParent` | `ControlledByParent` | **Preserve** | Automatically inherits `Private` access from parent `Invoice__c`. |
| `Hospital__c` | `ReadWrite` | `Private` | **Unchanged** | Master facility catalog; deferred. |
| `Department__c` | `ControlledByParent` | `ControlledByParent` | **Unchanged** | Child of `Hospital__c`. |
| `Doctor__c` | `ReadWrite` | `Private` | **Unchanged** | Affects `Doctor_Schedule__c` (`ControlledByParent`) and staff contact fields; deferred. |
| `Doctor_Schedule__c` | `ControlledByParent` | `ControlledByParent` | **Unchanged** | Child of `Doctor__c`. |
| `Lab_Test__c` | `ReadWrite` | `Private` | **Unchanged** | Master catalog; deferred. |

---

## 2. Live Data Context Verified

- `Account` OWD: `ReadWrite` (External: `Private`) — **untouched** by Wave 3.
- `Contact` count: **`11`** total (**`1`** with `AccountId != NULL`, **`10`** Account-less).
- `Doctor__c` count: **`20`** total, **`0`** mapped (`User__c != NULL`) — untouched.
- Transactional objects (`Appointment__c`, `Consultation_Note__c`, `Invoice__c`, `Invoice_Line__c`, `Lab_Order__c`, `Payment__c`): **`0`** live records.
- `PermissionSetAssignment` on the 4 MediBook Permission Sets: **`0`**.

---

## 3. Impact Analysis

- **Record Ownership & User Access:** Under `Private`, non-admin users only see records they own (or inherit via `viewAllRecords = true` on `MediBook_Hospital_Administrator`). Because `0` MediBook users are assigned today and `0` transactional records exist, **zero existing users lose live access**.
- **Apex `with sharing` / `without sharing` & `USER_MODE`:**
  - `MediBookSharingSecurityTest.testPlatformDoctorAppointmentVisibility()` explicitly checks `EntityDefinition.InternalSharingModel` and automatically tightens its assertion from `2` visible records to `1` visible record when `Appointment__c` is `Private`.
  - `AppointmentBookingService` conflict check queries existing appointments in system context (`without` `WITH USER_MODE`) after acquiring `Doctor__c` `FOR UPDATE` locks, so overlap prevention remains 100% intact.
  - `LabResultResource` / `LabResultService` run with system/integration context checked via explicit permission checks (`WITH USER_MODE` tested with authorized admin user).
- **Flows, LWCs, Reports & Dashboards:**
  - `MediBook_Appointment_Booking` Screen Flow & `slotPicker` LWC query master catalog objects (`Hospital__c`, `Department__c`, `Doctor__c`, `Doctor_Schedule__c`) which remain unchanged.
  - `MediBook Operations Command Centre` is a **dynamic dashboard** (runs as logged-in user); Admins with `viewAllRecords` retain full report visibility.
- **Parent-Child Visibility:** `Lab_Order__c` automatically becomes `Private` via `Appointment__c`; `Invoice_Line__c` automatically becomes `Private` via `Invoice__c`.
- **Unlocks Wave 4:** Moving `Appointment__c` and `Consultation_Note__c` to `Private` creates their platform `__Share` tables so Wave 4 Apex Managed Sharing can be built/validated later when separately approved.

---

## 4. Rollback Procedure

If any unexpected regression occurs:
1. Revert the 4 `*.object-meta.xml` files to their `recovery-snapshot/` sharing models (`Appointment__c`, `Consultation_Note__c`, `Invoice__c` → `ReadWrite`; `Contact` → `ControlledByParent`).
2. Re-deploy those 4 object metadata files to `MediBook360Org`.
3. Re-run `sf apex run test --target-org MediBook360Org --test-level RunLocalTests`.
*(Zero data loss risk because OWD changes never delete records.)*
