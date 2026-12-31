# MediBook 360 — Existing Org Data Inventory

**Date:** 2026-12-31  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**API Version:** `68.0`  
**Branch / Commit:** `phase-11-2-security-remediation` / `a31f2ad`  
**Mode:** **STRICTLY READ-ONLY**

---

## 1. Live Record Counts (All 13 Objects Verified)

| Object API Name | Live Count | Role in MediBook 360 |
|---|---:|---|
| `Account` | **`1`** | Standard CRM Account (linked to 1 `Contact`) |
| `Contact` | **`11`** | Canonical Patient model (`1` with `AccountId`, `10` Account-less) |
| `Hospital__c` | **`3`** | Master facility catalog (`HOSP-001`, `HOSP-002`, `HOSP-003`) |
| `Department__c` | **`12`** | Hospital departments (`0` orphaned) |
| `Doctor__c` | **`20`** | Clinician profiles (`0` orphaned; `0/20` mapped to `User__c`) |
| `Doctor_Schedule__c` | **`80`** | Recurring weekly schedules (`0` orphaned) |
| `Lab_Test__c` | **`10`** | Active lab test catalog (15 held rows in `data/import/lab_tests_delta.csv`) |
| `Appointment__c` | **`0`** | Transactional bookings (empty) |
| `Lab_Order__c` | **`0`** | Transactional lab orders (empty) |
| `Invoice__c` | **`0`** | Transactional invoices (empty) |
| `Invoice_Line__c` | **`0`** | Transactional invoice lines (empty) |
| `Payment__c` | **`0`** | Transactional payments (empty) |
| `Consultation_Note__c` | **`0`** | Transactional clinical notes (empty) |

**Total Live Records Across 13 Objects:** **`137`** (100% master/catalog & Contact/Account; 0 transactional).

## 2. Existing Local Repository CSV Files Found

- `data/import/`: `hospitals_delta.csv`, `departments_delta.csv`, `doctors_delta.csv`, `doctor_schedules_delta.csv`, `lab_tests_delta.csv` (15 held rows `LAB-011`–`LAB-025`).
- `data/templates/`: `hospitals.csv`, `departments.csv`, `doctors.csv`, `doctor_schedules.csv`, `lab_tests.csv`, `patients.csv`.
- `data/mappings/`: 5 mapping files for Phase 4 imports.
