# MediBook 360 — Phase 11.2 Wave 1 Apex Regression Report

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Test Run ID:** **`707gK00001IXvky`**  
**Command:** `sf apex run test --target-org MediBook360Org --test-level RunLocalTests --code-coverage --result-format human --wait 15`

---

## 1. Test Execution Summary

| Metric | Value |
|---|---|
| Outcome | **Passed** |
| Actual Test Methods | **29 / 29 passing (100%)** |
| `@TestSetup` Methods | 6 (reported together as CLI "Tests Ran: 35") |
| Failures | **0** |
| Skipped | **0** |
| Test Setup Time | 5,790 ms |
| Test Execution Time | 15,832 ms |
| Total Time | 21,622 ms |
| **Org-Wide Code Coverage** | **`92%`** |

---

## 2. Test Classes Verified

| Test Class | Test Methods Passed | Key Coverage Verified |
|---|---|---|
| `AppointmentBookingFlowActionTest` | 3 / 3 | Successful booking, overlap rejection, validation errors, lock failure, bulk 200 |
| `AppointmentTriggerHandlerTest` | 3 / 3 | Overlap scenarios, reschedule & lock simulation, bulk 200 appointments |
| `LabResultResourceTest` | 8 / 8 | 200 / 207 / 400 / 403 / 500 paths, bulk 200 (1 SOQL + 1 DML), repeat update |
| `MediBookFoundationTest` | 5 / 5 | Exception/constants, security util, selectors, bulk lab order lookup |
| `MediBookSharingSecurityTest` | 3 / 3 | Platform doctor visibility, billing CRUD block for doctor, factory billing builders |
| `PinCodeQueueableTest` | 4 / 4 | HTTP success, not found, malformed JSON, callout exception |
| `SlotServiceTest` | 3 / 3 | Break/booking exclusion, horizon limits, unsupported appointment type |

**Total:** **29 / 29 test methods passed.**

---

## 3. Code Coverage by Class

| Class / Trigger | Coverage |
|---|---|
| `MediBookConstants` | **100%** |
| `MediBookSecurityUtil` | **100%** |
| `MediBookSelectors` | **100%** |
| `AppointmentTriggerHandler` | **100%** |
| `AppointmentTrigger` | **100%** |
| `LabResultResource` | **100%** |
| `SlotService` | **94%** |
| `AppointmentBookingService` | **92%** |
| `LabResultService` | **91%** |
| `AppointmentBookingFlowAction` | **91%** |
| `PinCodeQueueable` | **89%** |
| `MediBookException` | 0% (empty exception subclass) |

---

## 4. Booking Functionality & Limitations

- All 3 `AppointmentBookingFlowActionTest` tests, all 3 `AppointmentTriggerHandlerTest` tests, and all 3 `SlotServiceTest` tests passed with 0 regressions.
- **Note:** `AppointmentBookingFlowAction.cls` lines 117 and 120 remain uncovered in the current test run because the running test user (System Administrator profile without `MediBook_Receptionist` assigned) exercises default profile FLS — adding dedicated persona `DescribeFieldResult` assertions from `PHASE_11_2_1_SECURITY_TEST_DESIGN.md` is recommended as a follow-up step once approved.
- **Cross-doctor `Private` isolation** remains pending future approval of OWD hardening, `Doctor__c.User__c` mapping, and Apex managed sharing.
