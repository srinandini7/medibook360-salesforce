# MediBook 360 — Phase 11.2.1: Refined Sharing Architecture

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Branch / Baseline Commit:** `phase-11-2-security-remediation` / `52048f4`  
**Status:** **DESIGN REFINEMENT ONLY — ROLES, GROUPS & APEX MANAGED SHARING DEFERRED**

---

## 1. Strategic Context

Per user decision following Phase 11.2:
- **Approved in principle (pending exact field review):** FLS additions for the 6 pending fields.
- **Deferred:** Custom Role Hierarchy, Public Groups, Sharing Rules, and Apex Managed Sharing.
- **Not approved for deployment:** OWD hardening.

This document refines the **target-state sharing architecture** so there are no design blind spots when roles, groups, and OWD hardening are revisited.

---

## 2. Persona Access Model (Target State)

| Persona | `Appointment__c` | `Consultation_Note__c` | `Contact` (Patient) | `Invoice__c` / `Invoice_Line__c` | `Payment__c` | `Hospital__c` / `Department__c` / `Doctor__c` / `Doctor_Schedule__c` |
|---|---|---|---|---|---|---|
| **Hospital Administrator** | All records (in org; future: scoped per hospital if multi-tenant) | Read-only (no create/edit per PermSet) | All records (`R/C/E`, no delete) | All records (`R/C/E`, no delete) | All records (`R/C/E`, no delete) | Full CRUD (`modifyAllRecords`) |
| **Receptionist** | Hospital-scoped (Read/Create/Edit) | **None** | Authorized booking/registration records (`R/C/E`) | **None** | **None** | Read-only |
| **Doctor** | **Own assigned appointments only** (`Doctor__r.User__c = $User.Id`) | **Own / assigned appointment notes only** | Patients with an appointment assigned to that doctor | **None** | **None** | Read-only (Edit own `Doctor_Schedule__c`) |
| **Billing Staff** | Read-only (for billing linkage) | **None** | Billing-relevant patient fields (`R`, Edit insurance fields) | Read/Create/Edit (no delete) | Read/Create/Edit (no delete) | Read-only |

---

## 3. Core Sharing Flows (Deferred Implementation)

### 3.1 Doctor Access to Own Appointments & Consultation Notes
- **Problem:** Appointments are typically created by a Receptionist (`OwnerId = Receptionist`), **not** the Doctor. Owner-based sharing alone will lock the Doctor out once OWD becomes `Private`.
- **Solution (Apex Managed Sharing — Deferred):**
  - On `Appointment__c` `after insert` / `after update` (when `Doctor__c` changes), resolve `Doctor__c.User__c`.
  - Insert `Appointment__Share` (`RowCause = 'Assigned_Doctor__c'`, `AccessLevel = 'Edit'`, `UserOrGroupId = Doctor__r.User__c`).
  - On reassignment, delete the old doctor's `Assigned_Doctor__c` share and insert the new doctor's share.
  - Apply the same pattern (or inherit via `Appointment__c` lookup check) for `Consultation_Note__c__Share` (`RowCause = 'Assigned_Doctor__c'`, `AccessLevel = 'Edit'`).
  - **Guardrail:** Skip sharing gracefully (do not fail booking) if `Doctor__c.User__c` is null, and log/flag the unmapped doctor for admin follow-up.

### 3.2 Receptionist & Billing Staff Access
- **Receptionist:** Access to create and manage appointments and register patients. When OWD moves to `Private`, Receptionists need either:
  - A **Criteria-based / Owner-based Sharing Rule** granting `MediBook_Receptionists` public group `ReadWrite` on `Appointment__c` and `Contact`, **or**
  - Hospital-specific public groups (`MediBook_Hosp_A_Reception`, etc.) if strict cross-hospital isolation is required.
- **Billing Staff:** Public group `MediBook_Billing_Staff` granted:
  - `Read` on `Appointment__c` and `Contact` (billing context).
  - `ReadWrite` on `Invoice__c` and `Payment__c` (`Invoice_Line__c` is `ControlledByParent` via `Invoice__c`).
  - **Zero** sharing rules and **zero** object permissions on `Consultation_Note__c`.

### 3.3 Hospital Administrator & Cross-Hospital Access
- Today `MediBook_Hospital_Administrator` uses `viewAllRecords = true` across transactional objects, which grants org-wide visibility across all 3 hospitals.
- If **cross-hospital isolation** becomes a business requirement in the future, replace `viewAllRecords = true` with hospital-specific Public Groups + Role Hierarchy branches (`Hospital_A_Admin`, `Hospital_B_Admin`, `Hospital_C_Admin`) and criteria-based sharing on `Appointment__c.Hospital__c`.
- **Current limitation:** `Invoice__c` and `Payment__c` do not have direct `Hospital__c` lookups; cross-hospital billing isolation would rely on `Invoice__c.Appointment__r.Hospital__c` (or adding a formula/lookup).

### 3.4 Role Hierarchy Implications
- Existing org roles are default Developer Edition sample roles (`CEO`, `CFO`, `COO`, Sales/Support) with **0** MediBook roles.
- **Risk:** If a Doctor user sits below a Receptionist or Billing Manager in a poorly designed Role Hierarchy, Salesforce **automatically** grants upward access via role hierarchy — **bypassing `Private` OWD**.
- **Rule:** Doctors, Receptionists, and Billing Staff must sit in **peer (non-ancestral) role branches** so upward roll-up only reaches Hospital/Executive Admin roles.

### 3.5 Sharing Recalculation & Existing Ownership
- **Existing records:** Only catalog records exist (`Hospital__c`: 3, `Department__c`: 12, `Doctor__c`: 20, `Doctor_Schedule__c`: 80, `Lab_Test__c`: 10, `Contact`: 11). Transactional objects (`Appointment__c`, `Consultation_Note__c`, `Lab_Order__c`, `Invoice__c`, `Invoice_Line__c`, `Payment__c`) all have **0** live records.
- **Recalculation strategy:** When Apex managed sharing is later enabled, ship a `Database.Batchable<SObject>` recalculation job (`MediBookSharingRecalcBatch`) that reconciles `Appointment__Share` and `Consultation_Note__Share` whenever `Doctor__c.User__c` is updated or a doctor is reassigned.

---

## 4. Access Leakage Risks Identified

| Risk ID | Leakage Path | Severity | Mitigation |
|---|---|---|---|
| **LEAK-01** | Live `ReadWrite` OWD on `Appointment__c`, `Consultation_Note__c`, `Contact`, `Invoice__c` allows any user with object Read permission to view/edit all records. | **High** | Acceptable only in current dev/single-admin state. Must harden to `Private` before adding real multi-user clinical accounts. |
| **LEAK-02** | `Doctor__c.User__c` is `0/20` populated — Apex/owner-based isolation cannot identify the assigned doctor. | **High** | Complete named user mapping plan (`PHASE_11_2_1_DOCTOR_USER_MAPPING_PLAN.md`) before enforcing `Private` OWD. |
| **LEAK-03** | Role hierarchy upward grant if `Doctor` role is placed below non-admin roles. | **Medium** | Keep `Doctor`, `Receptionist`, and `Billing` in parallel branches under `Hospital_Admin`. |
| **LEAK-04** | Report folder (`MediBook_Operations`) visibility ≠ record sharing, but combined with `ReadWrite` OWD it exposes aggregate/detail data broadly. | **Medium** | Restrict report folder sharing to Admin/Operations; enforce `Private` OWD on source objects before onboarding non-admin users. |
| **LEAK-05** | `MediBook_Doctor` PermSet currently has `allowEdit = true` on `Doctor_Schedule__c` with no sharing isolation (`ControlledByParent` via `Doctor__c`, currently `ReadWrite`). A doctor could edit another doctor's schedule. | **Medium** | Restrict `Doctor__c` OWD or remove `Edit` on `Doctor_Schedule__c` until `Doctor__c` sharing is enforced. |
