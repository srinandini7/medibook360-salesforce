# MediBook 360 — Phase 11.2.2: Doctor Isolation Test Design

**Date:** 2026-12-30  
**Branch / Baseline Commit:** `phase-11-2-security-remediation` / `76359fe`  
**Status:** **TEST DESIGN ONLY — NOT DEPLOYED**

---

## 1. Test Environment Split

| Type | Scope | Licence Cost | Proves |
|---|---|---|---|
| **Apex Simulated Tests (`@IsTest`, `System.runAs()`)** | Ephemeral `Standard Platform User` accounts created in `@TestSetup` and rolled back after execution. | **0** | Sharing service logic, trigger sync, duplicate-mapping rejection, bulk 200 safety, CRUD/FLS enforcement, and **`Private` OWD isolation once OWD is switched**. |
| **Real Org User Sharing Tests** | Named active users assigned to `MediBook_Doctor`, `MediBook_Receptionist`, `MediBook_Billing_Staff`, `MediBook_Hospital_Administrator`. | 1 per real user | End-to-end Lightning UI visibility, report/dashboard folder + record filtering, Flow screen execution, and actual production sharing rules. |

---

## 2. Twelve Mandatory Isolation Scenarios

| # | Scenario | Persona | Expected Outcome | Verification Mode |
|---|---|---|---|---|
| 1 | Doctor A accesses authorized appointment | Doctor A (`MediBook_Doctor`) | Returns Doctor A's `Appointment__c` (created by Receptionist, shared via `Assigned_Doctor__c`) | `@IsTest` (after OWD=`Private`) + Real User |
| 2 | Doctor A cannot access Doctor B's appointment | Doctor A | **0 rows returned** on `SELECT` with `USER_MODE` | `@IsTest` (after OWD=`Private`) + Real User |
| 3 | Doctor A cannot edit Doctor B's appointment | Doctor A | `DmlException` / `INSUFFICIENT_ACCESS_OR_READONLY` | `@IsTest` (after OWD=`Private`) |
| 4 | Doctor A accesses authorized consultation note | Doctor A | Returns Doctor A's `Consultation_Note__c` | `@IsTest` (after OWD=`Private`) + Real User |
| 5 | Doctor A cannot access another doctor's consultation note | Doctor A | **0 rows returned** | `@IsTest` (after OWD=`Private`) + Real User |
| 6 | Billing staff cannot access restricted clinical notes | Billing Staff (`MediBook_Billing_Staff`) | Blocked at CRUD (`ensureReadable` throws) and `USER_MODE` query | `@IsTest` (works today) + Real User |
| 7 | Receptionist accesses permitted booking records | Receptionist (`MediBook_Receptionist`) | Can create/read/edit authorized `Appointment__c` including `Hospital__c` & `Department__c` | `@IsTest` + Real User |
| 8 | Hospital administrator retains approved access | Hospital Admin (`MediBook_Hospital_Administrator`) | Reads all `Appointment__c` and `Consultation_Note__c` (no Edit on `Consultation_Note__c`) | `@IsTest` + Real User |
| 9 | Duplicate doctor-user mapping is rejected | Admin / Data Loader | `DmlException` (`DUPLICATE_VALUE`) on `Doctor__c.User_Id_Key__c` | `@IsTest` (works immediately after Phase 11.2.2 field+Flow deploy) |
| 10 | Unmapped doctor receives no unintended sharing | Unmapped Doctor (`User__c = NULL`) | Booking succeeds; **0** `Assigned_Doctor__c` share rows created | `@IsTest` (after OWD=`Private`) |
| 11 | Doctor reassignment removes obsolete access | Doctor A → Doctor B | Doctor A loses access (share deleted); Doctor B gains access (share inserted) | `@IsTest` (after OWD=`Private`) |
| 12 | Bulk 200-record updates generate correct shares | Admin / Batch | 200 `Appointment__c` inserts/reassignments stay well within SOQL/DML limits and create exact 1:1 `Assigned_Doctor__c` shares | `@IsTest` (after OWD=`Private`) |

---

## 3. Existing Test Alignment Note

`MediBookSharingSecurityTest.testPlatformDoctorAppointmentVisibility()` already branches cleanly on `EntityDefinition.InternalSharingModel` (`Private` vs. `ReadWrite`). When OWD is flipped to `Private` in a future approved wave, it will automatically assert strict 1-record isolation without modification.
