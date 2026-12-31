# MediBook 360 — Phase 11.2 Wave 4B Sharing Lifecycle Report

**Date:** 2026-12-30  
**Branch / Commit Baseline:** `phase-11-2-security-remediation` / `543955c`

---

| Event | Implemented Behavior | Verified In |
|---|---|---|
| `Appointment__c` insert | Grants `Assigned_Doctor__c` (`Edit`) if `Doctor__r.User__c` is non-null, active, and `!= OwnerId` | `testAppointmentAndNoteAccessIsolationAndReassignment`, `testDoctorUnmappingOwnerSkipAndNoteClear`, `testInactiveDoctorUserReceivesNoShare` |
| `Appointment__c.Doctor__c` reassignment | Deletes stale share, inserts new share, cascades to linked `Consultation_Note__c` records | `testAppointmentAndNoteAccessIsolationAndReassignment` |
| `Appointment__c.OwnerId` change | Re-syncs share (skips redundant share if new owner == doctor user) | `AppointmentTriggerHandler.afterUpdate` |
| `Appointment__c` delete (`SetNull` note cleanup) | `before delete` captures child note IDs before `SetNull` clears lookup; `after delete` removes stale `Consultation_Note__Share` rows | `testAppointmentDeleteCleansNoteShareAndUndeleteRestores` |
| `Appointment__c` undelete | Restores `Assigned_Doctor__c` share for active doctor | `testAppointmentDeleteCleansNoteShareAndUndeleteRestores` |
| `Consultation_Note__c` insert / update / undelete | Syncs share via `Appointment__r.Doctor__r.User__c`; clearing `Appointment__c` deletes stale share | `testAppointmentAndNoteAccessIsolationAndReassignment`, `testDoctorUnmappingOwnerSkipAndNoteClear` |
| `Doctor__c.User__c` change | `DoctorTrigger` calls `handleDoctorUserMappingChange` (inline sync ≤200 appts, else scoped `MediBookSharingRecalcBatch`) | `testDoctorUnmappingOwnerSkipAndNoteClear` |
| Bulk 200 + recalc batch | Single-pass reconciliation; idempotent (exact 200 shares, 0 duplicates) | `testBulk200AndBatchIdempotency` |
