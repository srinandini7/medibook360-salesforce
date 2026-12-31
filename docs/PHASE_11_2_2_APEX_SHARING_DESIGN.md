# MediBook 360 — Phase 11.2.2: Apex Managed Sharing Design

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Branch / Baseline Commit:** `phase-11-2-security-remediation` / `76359fe`  
**Status:** **DESIGN ONLY — NOT DEPLOYED**

---

## 1. Platform Prerequisite Check (`__Share` Objects)

| Object | Current Live Internal OWD | `__Share` Object Writable in Apex? | Required Prerequisite |
|---|---|---|---|
| `Appointment__c` | `ReadWrite` | **No** (not exposed while OWD is `ReadWrite`) | Change OWD to **`Private`** (requires separate approval) |
| `Consultation_Note__c` | `ReadWrite` | **No** (not exposed while OWD is `ReadWrite`) | Change OWD to **`Private`** (requires separate approval) |

> **Important:** Do **not** deploy `Appointment__Share` / `Consultation_Note__Share` DML classes until OWD is approved to move away from `ReadWrite`, otherwise compilation/runtime errors occur.

---

## 2. Apex Sharing Reasons (Proposed Metadata)

| Object | Sharing Reason API Name | Label | `AccessLevel` | Notes |
|---|---|---|---|---|
| `Appointment__c` | `Assigned_Doctor__c` | `Assigned Doctor` | `Edit` | Protected from manual UI deletion and recalculation collisions; survives owner changes |
| `Consultation_Note__c` | `Assigned_Doctor__c` | `Assigned Doctor` | `Edit` | Grants assigned clinician edit access even when note is created by another authorized user |

*(No broad public groups or uncontrolled role hierarchy access used for doctor-level isolation.)*

---

## 3. Existing Architecture Reuse (No Trigger Proliferation)

| Component | Existing Role | Proposed Minimal Change |
|---|---|---|
| `AppointmentTrigger.trigger` | `before insert, before update` | Extend to `before insert, before update, after insert, after update, after delete, after undelete` (single trigger per object) |
| `AppointmentTriggerHandler.cls` | Delegates `before*` to `AppointmentBookingService` | Add `afterInsert`, `afterUpdate`, `afterDelete`, `afterUndelete` delegating to `MediBookSharingService` |
| `AppointmentBookingService.cls` | `FOR UPDATE` locking + overlap validation | **No changes required** (booking logic untouched) |
| `MediBookSecurityUtil.cls` | CRUD/FLS helpers | **No changes required** |
| `MediBookSelectors.cls` | `WITH USER_MODE` selectors | **No changes required** (`getDoctorsById` already selects `User__c`) |
| `MediBookSharingService.cls` *(new)* | — | **`without sharing`** service class managing `Appointment__Share` and `Consultation_Note__Share` DML in system context (bulk-safe, idempotent) |
| `ConsultationNoteTrigger.trigger` *(new)* | — | Single lightweight trigger (`after insert, after update, after undelete`) delegating to `MediBookSharingService` |
| `DoctorTrigger.trigger` *(new)* | — | Single lightweight trigger (`after update` when `User__c` changes) invoking `MediBookSharingService` (or enqueueing `MediBookSharingRecalcBatch` for large doctor portfolios) |
| `MediBookSharingRecalcBatch.cls` *(new)* | — | `Database.Batchable<SObject>` reconciliation job to repair stale/missing shares and run after initial OWD flip |

---

## 4. Persona Sharing Rules Matrix

| Persona | `Appointment__c` | `Consultation_Note__c` | Mechanism |
|---|---|---|---|
| **Assigned Doctor** (`Doctor__r.User__c`) | **Edit** (own assigned only) | **Edit** (own/assigned appointment notes only) | Apex Managed Sharing (`RowCause = Assigned_Doctor__c`) |
| **Unrelated Doctor** | **None** | **None** | Blocked by `Private` OWD + no share row |
| **Receptionist** | Read/Edit (booking scope) | **None** | Deferred role/criteria sharing rule (`MediBook_Receptionists`); zero PermSet CRUD on `Consultation_Note__c` |
| **Billing Staff** | Read (billing linkage) | **None** | Deferred read-only sharing on `Appointment__c`; zero PermSet CRUD on `Consultation_Note__c` |
| **Hospital Administrator** | All records (View All via PermSet) | Read-only (View All via PermSet) | Existing `MediBook_Hospital_Administrator` PermSet (`viewAllRecords=true`, no edit on `Consultation_Note__c`) |

---

## 5. Transaction Boundaries & Error Handling

- **Bulk-safe:** Single SOQL for `Doctor__c.User__c`, single SOQL for existing `Assigned_Doctor__c` share rows, single `insert` / single `delete` DML using `Database.insert(toInsert, false)` / `Database.delete(toDelete, false)`.
- **Idempotent:** Skips inserting a share if an identical `(ParentId, UserOrGroupId, RowCause)` row already exists; skips deleting if absent.
- **No false booking failures:** If `Doctor__c.User__c` is `NULL` or `IsActive == false`, do **not** throw an exception or block appointment booking — skip share creation and emit a warning/log entry.
- **Partial failure handling:** Log any failed `SaveResult` / `DeleteResult` with record IDs; never silently swallow unexpected DML exceptions in production monitoring.
- **Owner == Target User:** Salesforce rejects inserting an `Edit` share for the record's own `OwnerId` (redundant share); explicitly skip `targetUserId == record.OwnerId` to avoid `FIELD_INTEGRITY_EXCEPTION` / duplicate errors.
