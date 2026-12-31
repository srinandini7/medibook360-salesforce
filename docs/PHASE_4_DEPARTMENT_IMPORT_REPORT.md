# MediBook 360 — Phase 4 Department Import Report

**Date:** 2026-12-29  
**Object:** `Department__c`  
**External ID / Upsert Key:** `Department_Code__c`  
**Parent Relationship Link:** `Hospital__r.Hospital_Code__c`  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`)  
**Source File:** `data/import/departments_delta.csv`

## Import Summary

| Metric | Value |
| :--- | :---: |
| Starting Record Count | **4** (`DEPT-001` – `DEPT-004`) |
| Target Record Count | **12** |
| Final Record Count | **12** |
| Records Processed | 8 (`DEPT-005` – `DEPT-012`) |
| Records Inserted / Upserted | **8** |
| Records Failed | **0** |
| Successful Bulk API 2.0 Job ID | **`750gK00000toR3lQAE`** (`JobComplete`) |

## Verification

- All 8 new departments linked cleanly to `HOSP-001`, `HOSP-002`, and `HOSP-003` via External ID `Hospital__r.Hospital_Code__c`.
- Existing records `DEPT-001` – `DEPT-004` preserved untouched.
- Verified final count via SOQL `SELECT COUNT() FROM Department__c` = **12**.
