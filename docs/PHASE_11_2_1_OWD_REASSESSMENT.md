# MediBook 360 — Phase 11.2.1: OWD Reassessment

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Branch / Baseline Commit:** `phase-11-2-security-remediation` / `52048f4`  
**Status:** **REASSESSMENT ONLY — OWD HARDENING IS NOT APPROVED FOR DEPLOYMENT**

---

## 1. Field-Level Sensitivity Inspection (`Hospital__c` and `Doctor__c`)

Before recommending `PublicReadOnly` vs `Private` on master-data objects, every field on `Hospital__c` and `Doctor__c` was inspected from local metadata (`force-app/` + `recovery-snapshot/`).

### 1.1 `Hospital__c` (11 custom fields)
- `Hospital_Code__c`, `Hospital_Type__c`, `Bed_Capacity__c`, `Is_Active__c`
- `Address__c`, `City__c`, `State__c`, `Country__c`, `Postal_Code__c`
- `Phone__c`, `Email__c` (facility contact info)
- **Sensitivity assessment:** Low. Publicly shareable hospital directory information; no patient PHI or individual staff personal data. **`PublicReadOnly` (internal) is safe.**

### 1.2 `Doctor__c` (14 custom fields)
- Directory/catalog fields: `Active__c`, `Status__c`, `Department__c`, `Specialisation__c`, `Qualification__c`, `Languages__c`, `Years_of_Experience__c`, `Slot_Length_in_Minutes__c`
- **Sensitive / semi-sensitive fields:**
  - `Email__c` (staff email)
  - `Phone__c` (staff phone)
  - `Medical_Registration_Number__c` (clinician regulatory credential / External ID)
  - `Consultation_Fee__c`, `Follow_up_Fee__c` (commercial pricing)
  - `User__c` (internal Salesforce User lookup)
- **Sensitivity assessment:** **Moderate.** Do **not** assume `PublicReadOnly` is automatically appropriate without FLS controls or evaluating `Doctor_Schedule__c`:
  1. `Doctor_Schedule__c` is **`ControlledByParent`** via `Doctor__c`. If `Doctor__c` is `PublicReadOnly`, every user with `Doctor_Schedule__c` `Edit` (currently `MediBook_Doctor`) is **read-only** on other doctors' schedules *unless* they have `modifyAllRecords` or Edit access on `Doctor__c` — wait: **`ControlledByParent` derives Edit access directly from parent Edit access**, so `PublicReadOnly` on `Doctor__c` actually **prevents** doctors from editing *their own* schedules too unless they own or are shared `Edit` on their `Doctor__c` record!
  2. `Email__c`, `Phone__c`, and `Medical_Registration_Number__c` remain visible on all 20 doctors to any user with Read FLS on those fields.
- **Refined recommendation:** Either keep `Doctor__c` `Private` with sharing rules / Apex share (`Read` to staff groups, `Edit` to owning doctor if doctors manage schedules), **or** set `Doctor__c` to `PublicReadOnly` **only if** (a) doctors do not edit `Doctor_Schedule__c` directly (Admin manages schedules) and (b) FLS hides `Phone__c` / `Email__c` / `Medical_Registration_Number__c` from roles that don't need them.

---

## 2. Complete 12-Object OWD Reassessment Matrix

*(All external OWDs remain `Private`. None of these changes are approved or deployed.)*

| # | Object | Existing Internal OWD | Reassessed Target OWD | Business Reason | Access Lost on Change | Sharing Mechanism Needed | Parent-Controlled Impact | Risk | Verification Method |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `Appointment__c` | `ReadWrite` | `Private` *(deferred)* | Prevent doctors from seeing/editing other doctors' appointments. | Doctors & Receptionists lose visibility to records they do not own. | Apex managed sharing (`Assigned_Doctor__c`) + Receptionist/Billing sharing rule. | **`Lab_Order__c` inherits access** (`ControlledByParent` via `Appointment__c`). | **High** (locks out doctors until `Doctor__c.User__c` is populated & sharing deployed). | `System.runAs()` + live `UserRecordAccess` check for Doctor A vs Doctor B. |
| 2 | `Consultation_Note__c` | `ReadWrite` | `Private` *(deferred)* | Protect sensitive clinical notes from unauthorized doctors/staff. | All non-owner users lose access. | Apex managed sharing to assigned doctor; Admin already has `viewAllRecords`. | None. | **High** (requires doctor mapping + sharing trigger). | Verify Doctor A cannot query Doctor B's note; Billing blocked at CRUD level. |
| 3 | `Contact` (Patient) | `ReadWrite` | `Private` *(deferred)* | Protect patient PII & health fields (`Allergies__c`, DOB, phone). | Users lose org-wide patient directory access. | Receptionist/Billing sharing rules; Doctor share for assigned patients. | None (Standard Account-less Contact note: check private-contact behavior if `AccountId` is null!). | **High** (duplicate matching & reception lookup flows must be verified). | `System.runAs()` test + verify `Patient_Duplicate_Alert` still fires. |
| 4 | `Invoice__c` | `ReadWrite` | `Private` *(deferred)* | Restrict financial records to Billing & Admin. | Non-billing users lose access (intended). | Sharing rule granting `MediBook_Billing_Staff` `ReadWrite`. | **`Invoice_Line__c` inherits access** (`ControlledByParent` via `Invoice__c`). | **Medium** (safe once Billing sharing rule is active). | Verify Billing sees invoices; Doctor/Receptionist blocked. |
| 5 | `Lab_Order__c` | `ControlledByParent` | `ControlledByParent` *(keep)* | Automatically follows `Appointment__c` clinical access. | Inherits whatever `Appointment__c` loses. | Driven by `Appointment__c` sharing. | Child of `Appointment__c`. | **Low** (no schema change). | Verify Lab Order follows parent Appointment visibility. |
| 6 | `Invoice_Line__c` | `ControlledByParent` | `ControlledByParent` *(keep)* | Automatically follows `Invoice__c` billing access. | Inherits whatever `Invoice__c` loses. | Driven by `Invoice__c` sharing. | Child of `Invoice__c`. | **Low** (no schema change). | Verify Invoice Line follows parent Invoice visibility. |
| 7 | `Payment__c` | `Private` | `Private` *(keep)* | Already hardened for financial protection. | None. | Sharing rule granting `MediBook_Billing_Staff` `ReadWrite` (currently only owners/Admin see payments). | None. | **Low** (already `Private`). | Verify Billing Staff can read/edit payments across billing team once rule exists. |
| 8 | `Hospital__c` | `ReadWrite` | `PublicReadOnly` *(deferred)* | Public facility directory; prevent accidental edits by non-admins. | Non-admins lose Edit (Admin has `modifyAllRecords`). | None needed for Read. | **`Department__c` inherits Read-Only** (`ControlledByParent`). | **Low** (no sensitive fields). | Verify Receptionist/Doctor can read Hospitals & Departments, cannot edit. |
| 9 | `Department__c` | `ControlledByParent` | `ControlledByParent` *(keep)* | Follows `Hospital__c` directory access. | Inherits `Hospital__c` Read-Only. | None needed for Read. | Child of `Hospital__c`. | **Low**. | Verify read access persists for booking Flow. |
| 10 | `Doctor__c` | `ReadWrite` | **`PublicReadOnly` (conditional)** or `Private` *(deferred)* | Prevent non-admins from modifying doctor profiles while protecting staff PII (`Email__c`, `Phone__c`, `Medical_Registration_Number__c`). | Non-admins lose Edit on `Doctor__c` **and** `Doctor_Schedule__c`. | If doctors self-edit schedules, grant `Edit` share on own `Doctor__c` (or shift schedule edits to Admin). Review FLS on `Email__c`/`Phone__c`/`Medical_Registration_Number__c`. | **`Doctor_Schedule__c` inherits access** (`ControlledByParent`). | **Medium** (impacts `Doctor_Schedule__c` editability + exposes staff contact fields if FLS is open). | Check `Doctor_Schedule__c` edit test + FLS review per persona. |
| 11 | `Doctor_Schedule__c` | `ControlledByParent` | `ControlledByParent` *(keep)* | Follows `Doctor__c` access. | Inherits `Doctor__c` decision. | Driven by `Doctor__c`. | Child of `Doctor__c`. | **Medium** (linked to `Doctor__c` decision). | Verify booking Flow still queries schedules cleanly. |
| 12 | `Lab_Test__c` | `ReadWrite` | `PublicReadOnly` *(deferred)* | Reference catalog of lab tests; only Admin maintains catalog. | Non-admins lose Edit (none have CRUD Edit anyway). | None needed for Read. | None. | **Low** (catalog data only). | Verify Doctor can read catalog for Lab Orders; cannot edit. |

---

## 3. Summary Recommendation

- **Do NOT deploy any OWD change in Phase 11.2.1.**
- **Lowest-risk future first wave (when approved):** `Hospital__c` (`PublicReadOnly`) and `Lab_Test__c` (`PublicReadOnly`), plus `Billing` sharing rule on `Payment__c`.
- **High-risk wave (blocked until `Doctor__c.User__c` + Apex managed sharing + roles/groups are approved):** `Appointment__c`, `Consultation_Note__c`, `Contact`, `Invoice__c`, and `Doctor__c`.
