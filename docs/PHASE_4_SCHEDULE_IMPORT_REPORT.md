# MediBook 360 — Phase 4 Doctor Schedule Import Report

**Date:** 2026-12-29  
**Object:** `Doctor_Schedule__c`  
**External ID / Upsert Key:** `Schedule_External_ID__c`  
**Parent Relationship Link:** `Doctor__r.Medical_Registration_Number__c` *(mandatory Skillwallet requirement)*  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`)  
**Source File:** `data/import/doctor_schedules_delta.csv`

## Import Summary

| Metric | Value |
| :--- | :---: |
| Starting Record Count | **10** (`SCH-001` – `SCH-010`) |
| Target Record Count | **80** |
| Final Record Count | **80** |
| Records Processed | 70 (`SCH-011` – `SCH-080`) |
| Records Inserted / Upserted | **70** |
| Records Failed | **0** |
| Failed Initial Attempt | Job `750gK00000toBdLQAU` (70 failed: `Name` is AutoNumber `DS-{0000}` and read-only) |
| Successful Bulk API 2.0 Job ID | **`750gK00000tntWoQAI`** (`JobComplete`) |

## Error Resolution

- **Root Cause (`750gK00000toBdLQAU`):** `INVALID_FIELD_FOR_INSERT_UPDATE: Unable to create/update fields: Name` — `Doctor_Schedule__c.Name` is an AutoNumber field (`DS-{0000}`).
- **Fix:** Removed the `Name` column from `data/import/doctor_schedules_delta.csv`, `data/templates/doctor_schedules.csv`, and `data/mappings/doctor_schedules_mapping.csv`, then re-ran the upsert cleanly.
- Result logs from the failed attempt were saved locally to `data/logs/750gK00000toBdLQAU-*-records.csv`.

## Relationship & Orphan Verification

- Every schedule resolved its `Doctor__c` lookup via **`Doctor__r.Medical_Registration_Number__c`** (`MED-1001` – `MED-1020`).
- SOQL orphan check: `SELECT COUNT() FROM Doctor_Schedule__c WHERE Doctor__c = null` = **0**.
- Verified final count via SOQL `SELECT COUNT() FROM Doctor_Schedule__c` = **80**.
