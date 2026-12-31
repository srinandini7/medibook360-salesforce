# MediBook 360 — Phase 11.2.1: Persona Security Test Design

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Branch / Baseline Commit:** `phase-11-2-security-remediation` / `52048f4`  
**Status:** **TEST DESIGN ONLY — NO NEW TEST CLASSES DEPLOYED**

---

## 1. Critical Distinction: Simulated Apex Tests vs. Real Org User Verification

| Verification Type | Mechanism | Consumes Licences? | Proves What? | Limitations |
|---|---|---|---|---|
| **Simulated Apex Tests (`@IsTest`)** | Ephemeral `User` records (`Standard Platform User`), `PermissionSetAssignment`, `System.runAs()` inside rolled-back test transaction. | **0** | CRUD/FLS enforcement, `WITH USER_MODE`, `MediBookSecurityUtil`, trigger/Flow logic, `Apex Managed Sharing` logic. | Runs against the org's **actual OWD**, so while `Appointment__c` / `Consultation_Note__c` remain `ReadWrite`, `System.runAs()` **cannot prove cross-doctor `Private` isolation**. |
| **Live Org User-Sharing Verification** | Real active named users assigned to MediBook Permission Sets & roles, tested via UI/SOQL/`UserRecordAccess`. | 1 per named user | End-to-end UI visibility, report/dashboard folder access, real `Private` OWD isolation, role hierarchy roll-up, Flow screens. | Requires consuming real licences (`Salesforce Platform`: 6 available) and approved OWD/sharing deployment. |

---

## 2. Persona-by-Persona Test Matrix

| Test ID | Persona | Scenario | Expected Result | Current Status (Pre-Remediation) | Verification Type |
|---|---|---|---|---|---|
| **SEC-DOC-01** | Doctor A (`MediBook_Doctor`) | Query Doctor B's `Appointment__c` | **Blocked (0 rows returned)** once `Appointment__c` OWD is `Private` & Apex sharing active. | **Blocked by `ReadWrite` OWD** (Doctor A currently sees Doctor B's appointment in live org OWD). | `@IsTest` (after OWD change) + Live User |
| **SEC-DOC-02** | Doctor A (`MediBook_Doctor`) | Query Doctor B's `Consultation_Note__c` | **Blocked (0 rows returned)** once `Consultation_Note__c` OWD is `Private`. | **Blocked by `ReadWrite` OWD**. | `@IsTest` (after OWD change) + Live User |
| **SEC-DOC-03** | Doctor A (`MediBook_Doctor`) | Query/create/update `Payment__c`, `Invoice__c`, `Invoice_Line__c` | **Blocked** (`NoAccessException` / CRUD denied). | **Enforced today** via PermSet (verified in `MediBookSharingSecurityTest.cls`). | `@IsTest` `System.runAs()` |
| **SEC-DOC-04** | Doctor A (`MediBook_Doctor`) | Read own `Appointment__c.Hospital__c`, `Department__c`, `Appointment_Code__c` | **Readable = true, Editable = false**. | Pending FLS deployment (Phase 11.2.1 matrix). | `@IsTest` `System.runAs()` |
| **SEC-REC-01** | Receptionist (`MediBook_Receptionist`) | Execute `AppointmentBookingFlowAction` to book an appointment | **Success**; `Hospital__c` and `Department__c` **populated** on the new `Appointment__c`. | Currently skipped by `isCreateable()` guard until FLS is deployed. | `@IsTest` + Manual Flow test |
| **SEC-REC-02** | Receptionist (`MediBook_Receptionist`) | Attempt to read/create `Consultation_Note__c` | **Blocked** (CRUD denied). | Enforced by PermSet. | `@IsTest` `System.runAs()` |
| **SEC-REC-03** | Receptionist (`MediBook_Receptionist`) | Attempt to read/create `Invoice__c`, `Invoice_Line__c`, `Payment__c` | **Blocked** (CRUD denied). | Enforced by PermSet. | `@IsTest` `System.runAs()` |
| **SEC-BIL-01** | Billing Staff (`MediBook_Billing_Staff`) | Create/edit `Invoice__c`, `Invoice_Line__c`, `Payment__c` including `Invoice_Number__c`, `Line_Item_Code__c`, `Payment__c.Status__c` | **Success** (`isCreateable()`/`isUpdateable()` = true). | Pending FLS deployment. | `@IsTest` `System.runAs()` |
| **SEC-BIL-02** | Billing Staff (`MediBook_Billing_Staff`) | Attempt to read `Consultation_Note__c` or `Contact.Allergies__c` | **Blocked** (no CRUD on `Consultation_Note__c`, no FLS on `Allergies__c`). | Enforced by PermSet. | `@IsTest` `System.runAs()` |
| **SEC-ADM-01** | Hospital Admin (`MediBook_Hospital_Administrator`) | Manage master data (`Hospital__c`, `Department__c`, `Doctor__c`, `Doctor_Schedule__c`, `Lab_Test__c`) and read `Consultation_Note__c` | **Full CRUD on master data; Read-only on `Consultation_Note__c`**. | Enforced by PermSet. | `@IsTest` + Live User |
| **SEC-ADM-02** | Hospital Admin (`MediBook_Hospital_Administrator`) | Read/Edit all 6 pending fields | **Readable = true, Editable = true**. | Pending FLS deployment. | `@IsTest` `System.runAs()` |
| **SEC-ADM-03** | Hospital Admin (`MediBook_Hospital_Administrator`) | Run `D1`, `D3`, `R1`, `R2` reports referencing `Appointment__c.Department__c` | Reports compile and return authorized rows with `Department__c` column/grouping. | Pending FLS deployment. | Live User |

---

## 3. Recommended Post-FLS Describe Assertions

When FLS is approved and deployed, add one focused assertion block per persona using `Schema.DescribeFieldResult` inside `System.runAs()`:
- **Admin:** `isAccessible() == true && isUpdateable() == true` for all 6 fields.
- **Receptionist:** `Hospital__c` & `Department__c` createable/updateable; `Appointment_Code__c` accessible-only; `Invoice_Number__c`, `Line_Item_Code__c`, `Payment__c.Status__c` not accessible.
- **Doctor:** `Appointment_Code__c`, `Hospital__c`, `Department__c` accessible-only; financial fields not accessible.
- **Billing Staff:** `Appointment_Code__c`, `Hospital__c`, `Department__c` accessible-only; `Invoice_Number__c`, `Line_Item_Code__c`, `Payment__c.Status__c` createable/updateable.

*Note:* Keep these assertions separate from record-visibility (`Private` OWD) assertions so CI clearly distinguishes FLS compliance from sharing compliance.
