# MediBook 360 — Phase 11.2 Wave 4A: Sharing Lifecycle Design

**Date:** 2026-12-30  
**Status:** **DESIGN ONLY — NO LIVE CHANGES**

---

## 1. `Appointment__c` Sharing Lifecycle

| Event | Trigger Context | `MediBookSharingService` Action |
|---|---|---|
| **Creation** | `after insert` | Resolve `Doctor__r.User__c` (must be non-null & `IsActive`). Insert `Appointment__Share(Assigned_Doctor__c, Edit)` if `targetUser != OwnerId`. |
| **Doctor assignment / reassignment** | `after update` (`Doctor__c` changed) | Delete stale `Assigned_Doctor__c` share(s) for previous user; insert new share for new active user. **Cascade:** re-sync all child `Consultation_Note__c` records linked via `Appointment__c`. |
| **Ownership change** | `after update` (`OwnerId` changed) | Re-verify share: Salesforce preserves Apex Sharing Reasons on owner change, **except** if new owner == `targetUserId` (skip/remove redundant share). |
| **Deletion** | `after delete` | Salesforce auto-deletes `Appointment__Share`. **Important:** because `Consultation_Note__c.Appointment__c` is a `SetNull` Lookup, query notes whose `Appointment__c` was cleared (via `oldMap` pre-delete capture in `before delete` or async cleanup) and **remove stale `Assigned_Doctor__c` note shares**! |
| **Undelete** | `after undelete` | Re-run `syncAppointmentShares(Trigger.new)` to restore `Assigned_Doctor__c` share if `Doctor__r.User__c` is active. |
| **Sharing recalculation** | `MediBookSharingRecalcBatch` | Reconciles desired vs. actual `Assigned_Doctor__c` rows across all `Appointment__c` records (insert missing, delete stale). |

## 2. `Consultation_Note__c` Sharing Lifecycle

| Event | Trigger Context | `MediBookSharingService` Action |
|---|---|---|
| **Note creation** | `after insert` | Resolve `Appointment__r.Doctor__r.User__c`. If non-null, active, and `!= OwnerId`, insert `Consultation_Note__Share(Assigned_Doctor__c, Edit)`. |
| **Appointment link changed / cleared** | `after update` (`Appointment__c` changed) | Delete previous `Assigned_Doctor__c` share; if new `Appointment__c != null`, insert share for new appointment's active doctor. If cleared (`null`), leave **zero** `Assigned_Doctor__c` shares. |
| **Doctor reassigned on parent Appointment** | `AppointmentTrigger` (`after update`) | Cascades automatically to all child `Consultation_Note__c` records via `syncConsultationNoteSharesByAppointmentIds(...)`. |
| **Note deletion** | `after delete` | Platform auto-deletes `Consultation_Note__Share`. |
| **Note undelete** | `after undelete` | Re-run `syncConsultationNoteShares(Trigger.new)` against current `Appointment__r.Doctor__r.User__c`. |

## 3. `Doctor__c.User__c` Mapping Change

- `DoctorTrigger` (`after update`, only when `User__c` changes) collects changed `Doctor__c` IDs and enqueues `MediBookSharingRecalcBatch` scoped to those doctors so historical and active `Appointment__c` / `Consultation_Note__c` shares swap atomically from old user → new active user (or clear completely if unmapped).
