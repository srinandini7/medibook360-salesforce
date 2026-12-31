# MediBook 360 — Phase 11.2.2: Sharing Lifecycle Matrix

**Date:** 2026-12-30  
**Branch / Baseline Commit:** `phase-11-2-security-remediation` / `76359fe`  
**Status:** **DESIGN ONLY — NOT DEPLOYED**

---

## Lifecycle Event Handling (`Appointment__c` & `Consultation_Note__c`)

| # | Lifecycle Event | Trigger / Entry Point | Action Taken by `MediBookSharingService` | Stale / Duplicate Share Prevention |
|---|---|---|---|---|
| 1 | **Creation (`after insert`)** | `AppointmentTrigger` / `ConsultationNoteTrigger` | Resolve `Doctor__c.User__c` (and confirm `User.IsActive == true`). Insert `Assigned_Doctor__c` (`Edit`) share if `targetUserId != null && targetUserId != OwnerId`. | Skips owner; checks existing map before insert (bulk-safe across 200 records). |
| 2 | **Doctor reassignment (`after update`, `Doctor__c` changed)** | `AppointmentTrigger` / `ConsultationNoteTrigger` | Query existing `Assigned_Doctor__c` shares for affected records. **Delete** obsolete share(s) for previous doctor's user; **insert** new share for new doctor's active user. Propagate to child `Consultation_Note__c` records linked via `Appointment__c` if note's doctor changes. | Deletes only `RowCause = Assigned_Doctor__c` rows that no longer match current `Doctor__r.User__c`; preserves unrelated manual/owner shares. |
| 3 | **Cancellation (`Status__c = 'Cancelled'`)** | `AppointmentTrigger` (`after update`) | **Retain** `Assigned_Doctor__c` share so the assigned doctor can still view cancelled appointment history (read/audit continuity). *(Optional future policy: downgrade to `Read` if business requires locking cancelled appointments.)* | No extra share created. |
| 4 | **Deletion (`after delete`)** | `AppointmentTrigger` / `ConsultationNoteTrigger` | Salesforce automatically deletes all `__Share` rows when the parent record is deleted. No explicit DML required. | N/A (platform-managed). |
| 5 | **Undelete (`after undelete`)** | `AppointmentTrigger` / `ConsultationNoteTrigger` | Salesforce does **not** guarantee restoration of Apex shares removed or stale during delete/doctor changes — re-run `syncShares(Trigger.new)` to restore/verify current `Assigned_Doctor__c` share. | Reconciles against current `Doctor__c.User__c`; avoids duplicates. |
| 6 | **Doctor–User mapping change (`Doctor__c.User__c` updated)** | `DoctorTrigger` (`after update`) | If a doctor has ≤200 active `Appointment__c` / `Consultation_Note__c` records, sync inline via Queueable; otherwise enqueue `MediBookSharingRecalcBatch` filtered to that `Doctor__c`. Remove shares for old user; add shares for new active user. | Uses `Set<Id>` + existing share map; safe across bulk doctor updates. |
| 7 | **Sharing recalculation (Admin / Post-OWD cutover)** | `MediBookSharingRecalcBatch` | Scans all `Appointment__c` and `Consultation_Note__c` records in chunks (scope 200), compares desired `Assigned_Doctor__c` shares against actual `__Share` rows, inserts missing, deletes stale. | Pure convergence/diff engine — safe to run repeatedly (idempotent). |
| 8 | **Duplicate shares** | All paths | Compare `(ParentId, UserOrGroupId)` composite key against queried `Assigned_Doctor__c` shares before inserting; skip if already present or equal to `OwnerId`. | Guarantees ≤1 `Assigned_Doctor__c` share per `(Parent, User)`. |
| 9 | **Stale shares** | Reassignment, mapping change, batch recalc | Delete any `Assigned_Doctor__c` share whose `UserOrGroupId` ≠ current active `Doctor__r.User__c` (or where `User__c == NULL` / inactive). | Never leaves orphaned doctor access behind. |
| 10 | **Bulk updates (200+ records)** | Trigger / Batch | Entire sync operates on `List`/`Map`/`Set` collections with fixed SOQL/DML count (≤3 SOQL, ≤2 DML per trigger invocation — governor-safe for 200-record batches). | Tested explicitly at 200 records. |
