# MediBook 360 — Phase 4 Doctor Import Report

**Date:** 2026-12-29  
**Object:** `Doctor__c`  
**External ID / Upsert Key:** `Medical_Registration_Number__c`  
**Parent Relationship Link:** `Department__r.Department_Code__c`  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`)  
**Source File:** `data/import/doctors_delta.csv`

## Import Summary

| Metric | Value |
| :--- | :---: |
| Starting Record Count | **5** (`MED-1001` – `MED-1005`) |
| Target Record Count | **20** |
| Final Record Count | **20** |
| Records Processed | 15 (`MED-1006` – `MED-1020`) |
| Records Inserted / Upserted | **15** |
| Records Failed | **0** |
| Successful Bulk API 2.0 Job ID | **`750gK00000tnmv5QAA`** (`JobComplete`) |

## Verification

- All 15 synthetic doctors use fictional names and synthetic registration numbers (`MED-1006` – `MED-1020`).
- All 15 parent links resolved via `Department__r.Department_Code__c`.
- Existing doctors `MED-1001` – `MED-1005` preserved untouched.
- Duplicate rule `Doctor__c.Doctor_Duplicate_Alert` (`Allow` + `Alert` + `Report`) remained active without blocking valid records.
- Verified final count via SOQL `SELECT COUNT() FROM Doctor__c` = **20**.
