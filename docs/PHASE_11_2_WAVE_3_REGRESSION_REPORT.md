# MediBook 360 — Phase 11.2 Wave 3 Apex Regression Report

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Post-OWD-Recalc Test Run ID:** **`707gK00001IYg8U`** *(executed after `owdUpdateFinished` at `14:37:02Z`)*  
**Interim Post-Deploy Run ID:** `707gK00001IXgIx` (33 / 33 passed, 92% coverage)

---

## 1. Test Execution Summary (`707gK00001IYg8U`)

| Metric | Value |
|---|---|
| Outcome | **Passed** |
| Actual Test Methods | **33 / 33 passing (100%)** |
| `@TestSetup` Methods | 7 (CLI reports `Tests Ran: 40` = 33 + 7) |
| Failures / Skipped | **0 / 0** |
| Test Setup Time | 5,967 ms |
| Test Execution Time | 16,417 ms |
| Total Time | 22,384 ms |
| **Org-Wide Code Coverage** | **`92%`** |

---

## 2. Highlights Under Live `Private` OWD

- **`MediBookSharingSecurityTest.testPlatformDoctorAppointmentVisibility`:** **Passed** — executed the **`Private` branch** asserting Doctor A sees **only 1** appointment (`apptA.Id`) and **cannot** see Doctor B's appointment!
- **`DoctorIdentityGuardrailsTest` (4/4):** **Passed** — Wave 2A identity guardrails remain 100% intact.
- **`AppointmentBookingFlowActionTest` (3/3), `AppointmentTriggerHandlerTest` (3/3), `SlotServiceTest` (3/3):** **Passed** — booking, conflict locking, and slot engine intact.
- **`LabResultResourceTest` (8/8), `MediBookFoundationTest` (5/5), `PinCodeQueueableTest` (4/4):** **Passed**.

---

## 3. Code Coverage by Class

| Class / Trigger | Coverage |
|---|---|
| `MediBookConstants`, `MediBookSecurityUtil`, `MediBookSelectors`, `AppointmentTriggerHandler`, `AppointmentTrigger`, `LabResultResource` | **100%** |
| `SlotService` | **94%** |
| `AppointmentBookingService` | **92%** |
| `LabResultService`, `AppointmentBookingFlowAction` | **91%** |
| `PinCodeQueueable` | **89%** |
| `MediBookException` | 0% (empty exception subclass) |
