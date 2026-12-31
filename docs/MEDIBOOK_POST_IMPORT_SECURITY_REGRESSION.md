# MediBook 360 — Post-Import Security Regression Report

**Date:** 2026-12-31  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Branch / Commit:** `phase-11-2-security-remediation` / `a31f2ad`  
**Test Run ID:** **`707gK00001Ij3IP`**  
**Mode:** **STRICTLY READ-ONLY — ZERO CHANGES, NO COMMIT**

---

## 1. Full Apex Regression Summary (`707gK00001Ij3IP`)

| Metric | Value |
|---|---|
| Outcome | **Passed** |
| Actual Test Methods | **43 / 43 passing (100%)** |
| `@TestSetup` Methods | 9 (CLI reports `Tests Ran: 52` = 43 + 9) |
| Failures / Skipped | **0 / 0** |
| Execution Time | 32,038 ms (total 52,053 ms incl. setup) |
| **Org-Wide Code Coverage** | **`92%`** |

## 2. Targeted Security Suites Verified

| Test Class | Result | Key Security Guarantee |
|---|---|---|
| `MediBookWave5SharingTest` | **1 / 1 Pass** | H1/H2 Receptionist & Billing hospital isolation; `Consultation_Note__c` blocked |
| `MediBookSharingServiceTest` | **7 / 7 Pass** | `Assigned_Doctor__c` share lifecycle, `UserRecordAccess`, reassignment, orphan note cleanup, manual share preservation, bulk 200 |
| `AppointmentTriggerHandlerTest` | **4 / 4 Pass** | `SEC-AUD-01` cross-owner overlap prevention under `Private` OWD |
| `SlotServiceTest` | **4 / 4 Pass** | `SEC-AUD-02` cross-owner slot occupancy & zero PII leak |
| `AppointmentBookingFlowActionTest` | **3 / 3 Pass** | Booking validation, lock simulation, bulk 200 |
| `DoctorIdentityGuardrailsTest` | **4 / 4 Pass** | Wave 2A uniqueness, Flow, inactive-user validation |
| `MediBookSharingSecurityTest` | **3 / 3 Pass** | `Private` OWD visibility & Doctor billing CRUD block |
| `MediBookFoundationTest` / `LabResultResourceTest` / `PinCodeQueueableTest` | **17 / 17 Pass** | Selectors, SecurityUtil, REST API, Queueable mocks |

## 3. Coverage Highlights

- `MediBookSharingRecalcBatch`: **`100%`**
- `AppointmentTrigger`, `ConsultationNoteTrigger`, `DoctorTrigger`, `MediBookSecurityUtil`, `MediBookSelectors`, `MediBookConstants`, `LabResultResource`: **`100%`**
- `SlotService` / `AppointmentTriggerHandler`: **`93%`**
- `MediBookSharingService` / `MediBookOccupancyHelper`: **`92%`**
- `AppointmentBookingService` / `AppointmentBookingFlowAction` / `LabResultService`: **`91%`**
- `PinCodeQueueable`: **`89%`**
