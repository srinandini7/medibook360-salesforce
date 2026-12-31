# MediBook 360 — CSV to Org Reconciliation Report

**Date:** 2026-12-31  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Branch / Commit:** `phase-11-2-security-remediation` / `a31f2ad`  
**Mode:** **STRICTLY READ-ONLY — ZERO IMPORTS OR UPDATES**

---

## 1. Summary Match Rates (All 7 Attached CSVs Verified)

| # | CSV File | Source Location | CSV Rows | Live Org Total | Exact Key Matches | Missing in Org | Data Quality Issues |
|---|---|---|---:|---:|---:|---:|---|
| 1 | `Hospitals.csv` | Desktop attachment | `3` | `3` | **3 / 3 (100%)** | `0` | `HOSP-001` Name mismatch: live `MediBook Eastern Hospital` vs CSV `MediBook Central Hospital` |
| 2 | `Departments.csv` | Desktop attachment | `4` | `12` | **4 / 4 (100%)** | `0` | Header `Hospital__r.Hospital_Code__c` holds Salesforce IDs (all valid) |
| 3 | `Doctors.csv` | Desktop attachment | `5` | `20` | **5 / 5 (100%)** | `0` | Trailing `\t` on `MED-1002` & `MED-1004` Dept IDs; header holds Salesforce IDs (all valid) |
| 4 | `Doctor_schedules.csv` | Desktop attachment | `10` | `80` | **10 / 10 (100%)** | `0` | Header `Doctor__r.Medical_Registration_Number__c` holds Salesforce IDs (all valid) |
| 5 | `Lab_Tests.csv` | Inline chat attachment | `10` | `10` | **10 / 10 (100%)** | `0` | None — 100% match on Name, Price, Sample Type, TAT |
| 6 | `Patients_formatted-v2.csv` | Desktop attachment | `10` | `11` (`Contact`) | **10 / 10 (100%)** | `0` | All 10 `MRN-0001`–`MRN-0010` exist as Account-less `Contact` records (+1 unrelated CRM `Contact`) |
| 7 | `Appointments.csv` | Desktop attachment | `10` | `0` | N/A (all new) | **`10`** | Trailing `\t` on Row 8 `Doctor__c` and Row 9 `Patient__c`; 2 historical rows fall on `Sunday` (`NO_SCH_ON_Sunday`) |

**Key Conclusion:** **Do NOT re-import** `Hospitals.csv`, `Departments.csv`, `Doctors.csv`, `Doctor_schedules.csv`, `Lab_Tests.csv`, or `Patients_formatted-v2.csv` — **100% of those records already exist in `MediBook360Org`.**

---

## 2. Row-by-Row Key Verification (No Unnecessary Patient PII)

### Hospitals (`Hospital_Code__c`)
- `HOSP-001` → `a00gK00001hU9PbQAK` — **MATCH** *(Name conflict: live `MediBook Eastern Hospital` vs CSV `MediBook Central Hospital` — preserve live org)*
- `HOSP-002` → `a00gK00001gzDfZQAU` — **EXACT MATCH** (`MediBook City Hospital`)
- `HOSP-003` → `a00gK00001gzDfaQAE` — **EXACT MATCH** (`MediBook Riverside Hospital`)

### Departments (`Department_Code__c`)
- `DEPT-001` (`a01gK000026M7XpQAK`, Cardiology), `DEPT-002` (`a01gK000026M7XqQAK`, Neurology), `DEPT-003` (`a01gK000026M7XrQAK`, GeneralMedicine), `DEPT-004` (`a01gK000026M7XsQAK`, Orthopedics) — **4 / 4 MATCH** (all CSV Hospital IDs valid).

### Doctors (`Medical_Registration_Number__c`)
- `MED-1001` (`a02gK00000ZiDqDQAV`, `HOSP-002/DEPT-001`) — **MATCH**
- `MED-1002` (`a02gK00000ZiDqEQAV`, `HOSP-002/DEPT-002`) — **MATCH** *(trailing `\t` on CSV `Department` ID)*
- `MED-1003` (`a02gK00000ZiDqFQAV`, `HOSP-003/DEPT-003`) — **MATCH**
- `MED-1004` (`a02gK00000ZiDqGQAV`, `HOSP-003/DEPT-004`) — **MATCH** *(trailing `\t` on CSV `Department` ID)*
- `MED-1005` (`a02gK00000ZiDqHQAV`, `HOSP-002/DEPT-001`) — **MATCH**

### Doctor Schedules (`Schedule_External_ID__c`)
- `SCH-001` through `SCH-010` — **10 / 10 MATCH** on `Day_of_Week__c` and valid live `Doctor__c` IDs.

### Lab Tests (`Test_Code__c`)
- `LAB-001` through `LAB-010` — **10 / 10 EXACT MATCH** (Price, Sample Type, TAT).

### Patients (`Medical_Record_Number__c` only — PII omitted)
- `MRN-0001` → `003gK00001MEiTqQAL` through `MRN-0010` → `003gK00001MEiTzQAL` — **10 / 10 MATCH** (all Account-less).
