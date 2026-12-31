# MediBook 360 — Phase 11.2 Wave 4A: Doctor Managed Sharing Architecture

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**API Version:** `68.0`  
**Branch / Starting Commit:** `phase-11-2-security-remediation` / `543955c`  
**Status:** **ARCHITECTURE ONLY — NO LIVE CHANGES, NO SOURCE EDITS, NO COMMIT**

---

## 1. Verified Data Model & Security Baseline

| Object | Live OWD | Share Object | Doctor Identity Link | Notes |
|---|---|---|---|---|
| `Appointment__c` | `Private` | **`Appointment__Share`** (live) | `Appointment__c.Doctor__r.User__c` | Optional `Hospital__c` / `Department__c` lookups; FLS deployed in Wave 1 |
| `Consultation_Note__c` | `Private` | **`Consultation_Note__Share`** (live) | `Consultation_Note__c.Appointment__r.Doctor__r.User__c` | **No direct `Doctor__c` field**; `Appointment__c` is a nullable `Lookup` (`SetNull`) |
| `Doctor__c` | `ReadWrite` | N/A | `Doctor__c.User__c` (`trackHistory=true`) + unique `User_Id_Key__c` | Wave 2A active; **`0 / 20` mapped** |
| `Contact` / `Invoice__c` / `Payment__c` | `Private` | Standard / Custom | — | Out of scope for Wave 4B doctor sharing |

*(Prior foundation intact: Wave 1 FLS `76359fe`, Wave 2A guardrails `40c9ab9`, Wave 3 OWD `61ad0b2`, `SEC-AUD-01/02` `543955c`, `35/35` passing, `92%` coverage.)*

---

## 2. Apex Sharing Reasons (`<sharingReasons>`)

| Object | Sharing Reason API Name | Label | `AccessLevel` | Purpose |
|---|---|---|---|---|
| `Appointment__c` | `Assigned_Doctor__c` | `Assigned Doctor` | `Edit` | Protected Apex share for assigned doctor; survives owner changes and blocks manual deletion |
| `Consultation_Note__c` | `Assigned_Doctor__c` | `Assigned Doctor` | `Edit` | Protected Apex share matching the linked appointment's assigned active doctor |

---

## 3. Proposed Wave 4B Components

| Component | Type | Sharing Mode | Responsibility |
|---|---|---|---|
| `Appointment__c.Assigned_Doctor__c` | SharingReason | Metadata | Typed `RowCause` on `Appointment__Share` |
| `Consultation_Note__c.Assigned_Doctor__c` | SharingReason | Metadata | Typed `RowCause` on `Consultation_Note__Share` |
| `MediBookSharingService.cls` | Apex Class | `without sharing` + `WITH SYSTEM_MODE` | Single bulk-safe, idempotent engine syncing `Appointment__Share` and `Consultation_Note__Share` (skip `OwnerId`, skip null/inactive `User__c`, insert missing, delete stale) |
| `MediBookSharingRecalcBatch.cls` | Apex Class | `without sharing` + `WITH SYSTEM_MODE` | `Database.Batchable<SObject>` reconciliation job for initial cutover, `Doctor__c.User__c` mass updates, and drift repair |
| `AppointmentTrigger.trigger` + `AppointmentTriggerHandler.cls` | Extend existing | Inherits | Add `after insert, after update, after delete, after undelete` → call `MediBookSharingService` (zero changes to `AppointmentBookingService` or `MediBookOccupancyHelper`) |
| `ConsultationNoteTrigger.trigger` | New Trigger | Delegates | Single trigger (`after insert, after update, after undelete`) → call `MediBookSharingService.syncConsultationNoteShares(...)` |
| `DoctorTrigger.trigger` | New Trigger | Delegates | Single trigger (`after update` when `User__c` changes) → enqueue `MediBookSharingRecalcBatch` (or inline sync if small) for affected `Doctor__c` IDs |
| `MediBookSharingServiceTest.cls` | Apex Test | `@IsTest` | Full isolation, reassignment, delete/undelete, `OwnerId` skip, unmapped doctor, duplicate prevention, and bulk 200 tests |

> **Critical API 68.0 Implementation Note (from `SEC-AUD-01/02`):** Pair `without sharing` with explicit **`WITH SYSTEM_MODE`** on all internal `__Share` / `Doctor__c` / `Appointment__c` / `Consultation_Note__c` reconciliation queries inside `MediBookSharingService` and `MediBookSharingRecalcBatch` so `System.runAs()` and non-admin trigger contexts always converge accurately.

---

## 4. Security Safeguards

- **No cross-doctor leakage:** Only `RowCause = Assigned_Doctor__c` pointing to the current active `Doctor__r.User__c` exists; stale rows are deleted on reassignment/unmapping.
- **No cross-hospital leakage:** Doctor shares are strictly per assigned `Appointment__c` / `Consultation_Note__c` — never org-wide or hospital-wide groups.
- **No duplicate shares:** Pre-query existing `Assigned_Doctor__c` rows keyed by `(ParentId, UserOrGroupId)` before inserting; skip when `targetUserId == OwnerId`.
- **No unauthorized manual sharing:** Apex Sharing Reasons prevent standard users from removing/re-purposing `Assigned_Doctor__c` shares.
- **No billing exposure:** `MediBook_Billing_Staff` has zero CRUD on `Consultation_Note__c` and never receives any `Assigned_Doctor__c` share.
- **Bulk & race safety:** Fixed SOQL/DML counts (≤3 SOQL, ≤2 DML per trigger batch) using `Database.insert/delete(list, false)`.
