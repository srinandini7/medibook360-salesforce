# MediBook 360 — Phase 11.2 Security Remediation: `SEC-AUD-02` Slot Availability Fix

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Deploy IDs:** `0AfgK00000gZj5JSAS` (main fix) · `0AfgK00000gZR5DSAW` (test fix)  
**Test Run ID:** `707gK00001IY2mY` (`35 / 35` passed, `92%` org-wide coverage)

---

## 1. Original Problem & Root Cause

`SlotService.getAvailableSlots()` ran `with sharing` and queried existing `Appointment__c` occupancy using `WITH USER_MODE`. After Wave 3 moved `Appointment__c` OWD to **`Private`**, non-owner users browsing `slotPicker` could not see booked slots owned by other users — causing occupied slots to appear available.

## 2. Minimal Architecture Change

- Kept `SlotService` declared **`public with sharing`** and preserved the exact **`List<SlotOption>`** response contract used by `slotPicker` LWC (zero JS changes needed).
- Replaced the `WITH USER_MODE` occupancy query with **`MediBookOccupancyHelper.getOccupiedWindows(doctorId, blockingStatuses, dayStart, dayEnd)`** (`without sharing` + **`WITH SYSTEM_MODE`**):
  - Queries **only `Start__c, End__c`** filtered by `Doctor__c`, `Status__c IN :blockingStatuses`, and day bounds.
  - Returns only `TimeWindow` (`Datetime startDt; Datetime endDt;`) — **zero patient name, MRN, `Patient__c`, `Contact`, notes, or `Appointment__c.Id` exposed**.
- Preserved all existing validation rules (null checks, 30-day horizon, `Active__c == true`, `appointmentType` check, break exclusion, Morning/Afternoon/Evening periods).
- Added `SlotServiceTest.testCrossOwnerBookingBlocksSlotWithoutPiiLeak()` verifying:
  - Receptionist B sees `0` of Receptionist A's appointments under `WITH USER_MODE`.
  - Cross-owner `Booked` slot (11:00) is **excluded** from `getAvailableSlots()`.
  - Cross-owner `Cancelled` slot (11:30) remains **available**.
  - Other doctor's appointment (12:00) does **not** block the slot.
  - Serialized `SlotOption` JSON contains **no** patient name, MRN, or `Patient__c`.
