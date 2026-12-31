# MediBook 360 — Data Utilization Implementation Plan

**Date:** 2026-12-31  
**Status:** **RECONCILIATION COMPLETE — AWAITING APPROVAL TO IMPORT `Appointments.csv`**

---

## Recommended Safe Next Step

1. **Do NOT re-import master/patient data:** `Hospitals` (3/3), `Departments` (4/4), `Doctors` (5/5), `Doctor_Schedules` (10/10), `Lab_Tests` (10/10), and `Patients` (10/10) **already exist 100%** in `MediBook360Org`.
   - Preserve live `HOSP-001` name (`MediBook Eastern Hospital`) rather than overwriting with CSV (`MediBook Central Hospital`).
2. **Create a cleaned copy** of `Appointments.csv` (trim `\t` from Row 8 `Doctor__c` and Row 9 `Patient__c`, optionally derive `Hospital__c` and `Department__c` from each `Doctor__c`, convert to UTF-8 without BOM + LF).
3. **Upon your explicit approval, choose import scope:**
   - **Option A (All 10 rows):** Direct Bulk API 2.0 insert through `AppointmentTrigger` / `AppointmentBookingService` (accepting Rows 1–2 as historical Sunday exceptions).
   - **Option B (Recommended — 4 Future rows only, Rows 5–8):** Strictly schedule-compliant future `Booked` appointments.
   - **Option C (8 schedule-compliant rows, excluding Sunday Rows 1–2):** All rows matching live `Doctor_Schedule__c` days.
4. **Post-import verification:** Confirm record counts, zero overlaps, and Wave 4B/5B sharing behavior remains intact.
