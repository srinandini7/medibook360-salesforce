# MediBook 360 — Phase 11.2 Wave 4C Sharing Regression Report

**Date:** 2026-12-30  
**Test Run ID:** **`707gK00001IY0BU`** (`42 / 42` passed, `0` failed, `92%` coverage)

---

| Scenario | Test Method | Verified? |
|---|---|---|
| Appointment create & correct doctor `UserRecordAccess` | `testAppointmentAndNoteAccessIsolationAndReassignment` | ✅ |
| Wrong doctor / cross-hospital denied | `testAppointmentAndNoteAccessIsolationAndReassignment` | ✅ |
| Consultation Note follows Appointment | `testAppointmentAndNoteAccessIsolationAndReassignment` | ✅ |
| Appointment doctor reassignment (old revoked, new granted) | `testAppointmentAndNoteAccessIsolationAndReassignment` | ✅ |
| `Doctor__c.User__c` reassignment swaps Appointment & Note access | `testDoctorUserReassignmentSwapsAppointmentAndNoteAccess` | ✅ |
| Doctor unmapping removes managed shares | `testDoctorUnmappingOwnerSkipAndNoteClear` | ✅ |
| Clearing `Consultation_Note__c.Appointment__c` removes stale share | `testDoctorUnmappingOwnerSkipAndNoteClear` | ✅ |
| `Appointment__c` delete cleans stale `SetNull` note share | `testAppointmentDeleteCleansNoteShareAndUndeleteRestores` | ✅ |
| `Appointment__c` undelete restores share | `testAppointmentDeleteCleansNoteShareAndUndeleteRestores` | ✅ |
| `OwnerId` skip & unmapped doctor skip | `testDoctorUnmappingOwnerSkipAndNoteClear` | ✅ |
| Inactive doctor user receives zero share | `testInactiveDoctorUserReceivesNoShare` | ✅ |
| Bulk 200 + scoped batch idempotency | `testBulk200AndBatchIdempotency` | ✅ |
| Org-wide batch, empty scope, orphan note cleanup & manual share preservation | `testOrgWideRecalcBatchCleansOrphanNotesAndPreservesManualShares` | ✅ |
| Billing Staff blocked from `Consultation_Note__c` | `testAppointmentAndNoteAccessIsolationAndReassignment` | ✅ |
| Cross-owner overlap & slot occupancy (`SEC-AUD-01/02`) | `AppointmentTriggerHandlerTest`, `SlotServiceTest` | ✅ |
