# MediBook 360 — Phase 4 CSV Validation Report

**Date:** 2026-12-29  
**Status:** **PASS — Zero Collisions, Zero Duplicates, All Parent Codes Valid**

| Dataset | Rows | Unique Keys | Collisions w/ Existing | Parent Link Field | Valid? |
| :--- | :---: | :---: | :---: | :--- | :---: |
| `hospitals_delta.csv` | 1 | 1 (`HOSP-001`) | 0 | None | PASS |
| `departments_delta.csv` | 8 | 8 (`DEPT-005`–`012`) | 0 | `Hospital__r.Hospital_Code__c` (`HOSP-001`..`003`) | PASS |
| `doctors_delta.csv` | 15 | 15 (`MED-1006`–`1020`) | 0 | `Department__r.Department_Code__c` (`DEPT-005`..`012`) | PASS |
| `doctor_schedules_delta.csv` | 70 | 70 (`SCH-011`–`080`) | 0 | `Doctor__r.Medical_Registration_Number__c` (`MED-1001`..`1020`) | PASS |
| `lab_tests_delta.csv` *(prepared)* | 15 | 15 (`LAB-011`–`025`) | 0 | None | PASS (pending count confirmation) |

## Picklist & Time Checks
- `Hospital__c.State__c`: `West Bengal` (valid dependent picklist value under `Country__c = India`).
- `Doctor_Schedule__c.Day_of_Week__c`: All values in `{Monday..Saturday}`, zero duplicate day per doctor.
- Times: `09:00:00.000Z` < Break `13:00:00.000Z`–`14:00:00.000Z` < `17:00:00.000Z` (ISO UTC format matching existing `SCH-001`–`SCH-010`).
