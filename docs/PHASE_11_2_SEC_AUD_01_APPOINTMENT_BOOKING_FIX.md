# MediBook 360 — Phase 11.2 Security Remediation: `SEC-AUD-01` Appointment Booking Fix

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Deploy IDs:** `0AfgK00000gZj5JSAS` (main fix) · `0AfgK00000gZR5DSAW` (test `MIXED_DML` fix)  
**Test Run ID:** `707gK00001IY2mY` (`35 / 35` passed, `92%` org-wide coverage)

---

## 1. Original Problem & Root Cause

After Wave 3 moved `Appointment__c` OWD to **`Private`**, `AppointmentBookingService` remained declared `public with sharing` and queried existing appointments without a dedicated privileged boundary. Under API 68.0 and live `Private` OWD, a non-owner user (e.g., Receptionist B) could not see another user's (Receptionist A's) overlapping `Appointment__c`, silently bypassing double-booking protection.

## 2. Minimal Architecture Change

- Kept `AppointmentBookingService` declared **`public with sharing`** (no global `without sharing` widening).
- Added minimal top-level helper **`MediBookOccupancyHelper.cls`** (`public without sharing` with explicit **`WITH SYSTEM_MODE`** on its three narrow queries):
  - `lockDoctors(Set<Id> doctorIds)` — preserves `FOR UPDATE` locking on `Doctor__c`.
  - `getBlockingWindowsByDoctor(...)` — queries **only `Doctor__c, Start__c, End__c`** and returns non-PII `List<TimeWindow>` (`Datetime startDt; Datetime endDt;`). Never queries or returns `Patient__c`, `Contact`, notes, or `Appointment__c.Id`.
- Added `AppointmentTriggerHandlerTest.testCrossOwnerOverlapBlockedUnderPrivateOwd()` proving Receptionist B sees `0` of Receptionist A's appointments under `WITH USER_MODE`, yet Receptionist B's overlapping booking is rejected with `CONFLICT_ERROR` while a non-overlapping booking succeeds.

## 3. Key Platform Finding During Validation

Dry-runs `0AfgK00000gZfzNSAS` and `0AfgK00000gZhDBSA0` proved that in API 68.0 Apex, **neither** a `private without sharing` inner class **nor** a top-level `without sharing` class returned other owners' rows under `System.runAs(recB)` until explicit **`WITH SYSTEM_MODE`** was added to the three queries in `MediBookOccupancyHelper`. Adding `WITH SYSTEM_MODE` resolved both cross-owner tests immediately.

## 4. Remaining Limitations

- Multi-transaction concurrent race testing cannot execute inside a single synchronous `@IsTest` transaction; locking relies on Salesforce's `FOR UPDATE` row lock on `Doctor__c`.
- Real named-user UI verification awaits provisioning named staff accounts (`0` `PermissionSetAssignment`s today).
