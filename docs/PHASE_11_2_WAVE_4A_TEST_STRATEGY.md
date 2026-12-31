# MediBook 360 — Phase 11.2 Wave 4A: Test Strategy

**Date:** 2026-12-30  
**Status:** **DESIGN ONLY — NO LIVE CHANGES**

---

## 1. Automated Apex Tests (`MediBookSharingServiceTest.cls`, `@IsTest`, 0 Licences)

| # | Scenario | Key Assertion |
|---|---|---|
| 1 | Correct doctor access (Receptionist-owned `Appointment__c`) | Doctor A sees & edits own appointment via `Assigned_Doctor__c` share |
| 2 | Wrong doctor denied | Doctor B sees **0** rows of Doctor A's appointment under `WITH USER_MODE` |
| 3 | Correct doctor accesses `Consultation_Note__c` | Doctor A sees & edits note linked to Doctor A's appointment |
| 4 | Wrong doctor denied `Consultation_Note__c` | Doctor B sees **0** rows of Doctor A's note |
| 5 | Doctor reassignment (`Appointment__c.Doctor__c`: A → B) | Doctor A share deleted (`0` rows visible); Doctor B gains both Appointment + child Consultation Note |
| 6 | Clearing `Consultation_Note__c.Appointment__c` | Stale `Assigned_Doctor__c` share deleted |
| 7 | `Appointment__c` delete + undelete | Delete removes share; undelete restores active doctor's share |
| 8 | `Consultation_Note__c` delete + undelete | Undelete restores active doctor's share |
| 9 | Unmapped / inactive doctor | **0** `Assigned_Doctor__c` rows created; booking still succeeds |
| 10 | Owner == assigned doctor | No duplicate/failing share insert attempted (`OwnerId` skipped) |
| 11 | Duplicate prevention & recalculation batch | Running `MediBookSharingRecalcBatch` twice yields exact 1:1 shares (idempotent) |
| 12 | Bulk 200 appointments + reassignments | Stays cleanly inside SOQL/DML governor limits; exact 200 shares created/swapped |
| 13 | Cross-hospital isolation | Doctor in Hospital A does not receive shares for Hospital B appointments |
| 14 | Billing persona isolation | `MediBook_Billing_Staff` blocked from `Consultation_Note__c` CRUD & `USER_MODE` queries |

## 2. Actual User-Context Production Verification (Post-Provisioning)

After real named users are provisioned within Developer Edition limits (`6` Platform, `2` SF available) and mapped to `Doctor__c.User__c`:
- Verify real Doctor A / Doctor B login sessions against Lightning UI, list views, reports, and Flow screens.
- Confirm `UserRecordAccess` reports `HasReadAccess`/`HasEditAccess = true` only for assigned records.
