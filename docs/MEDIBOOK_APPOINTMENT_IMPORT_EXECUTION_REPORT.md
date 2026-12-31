# MediBook 360 — Appointment Import Execution Report (Option B)

**Date:** 2026-12-31  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Branch / Commit:** `phase-11-2-security-remediation` / `a31f2ad`  
**Import Pathway:** `AppointmentBookingFlowAction.bookAppointments()` → `AppointmentTrigger` → `AppointmentBookingService` → `MediBookOccupancyHelper` → `MediBookSharingService`  
**Status:** **SUCCEEDED — 4 / 4 APPROVED FUTURE APPOINTMENTS IMPORTED**

---

## 1. Imported Records (Rows 5–8 Only; Rows 1–4 & 9–10 Skipped)

| Source Row | Salesforce ID | Name | Original `Doctor__c` | Normalized `Doctor__c` | `Patient__c` (MRN) | Start (IST → UTC) | End (UTC) | Type / Status | Channel / Has Lab |
|---:|---|---|---|---|---|---|---|---|---|
| **5** | **`a04gK00000iHcKTQA0`** | `APT-000001` | `a02gK00000ZiDqFQAV` | `a02gK00000ZiDqFQAV` (`MED-1003`) | `003gK00001MEiTuQAL` (`MRN-0005`) | `09:00` → `2027-01-04T03:30:00Z` | `03:45:00Z` | `Follow-up` / `Booked` | `Phone` / `false` |
| **6** | **`a04gK00000iHcKUQA0`** | `APT-000002` | `a02gK00000ZiDqDQAV` | `a02gK00000ZiDqDQAV` (`MED-1001`) | `003gK00001MEiTvQAL` (`MRN-0006`) | `10:00` → `2027-01-04T04:30:00Z` | `04:45:00Z` | `New` / `Booked` | `Walk-in` / `false` |
| **7** | **`a04gK00000iHcKVQA0`** | `APT-000003` | `a02gK00000ZiDqGQAV` | `a02gK00000ZiDqGQAV` (`MED-1004`) | `003gK00001MEiTwQAL` (`MRN-0007`) | `11:00` → `2027-01-05T05:30:00Z` | `05:45:00Z` | `New` / `Booked` | `Phone` / `true` |
| **8** | **`a04gK00000iHcKWQA0`** | `APT-000004` | `"a02gK00000ZiDqEQAV\t"` | `a02gK00000ZiDqEQAV` (`MED-1002`) | `003gK00001MEiTxQAL` (`MRN-0008`) | `12:00` → `2027-01-05T06:30:00Z` | `06:45:00Z` | `Teleconsultation` / `Booked` | `Phone` / `false` |

## 2. Skipped Rows (Per Option B Approval)

- **Rows 1–4 & 9–10** (6 historical rows from `2026-12-20`–`2026-12-23`): **Not imported.**
- **Master/patient CSVs:** **Not re-imported** (100% reused existing org records).

## 3. Execution Notes

- First anonymous Apex invocation hit PowerShell UTF-8 BOM at col 1; re-wrote script as UTF-8 without BOM and executed cleanly (0 failures, 6 SOQL, 2 DML, 4/4 `success=true`).
