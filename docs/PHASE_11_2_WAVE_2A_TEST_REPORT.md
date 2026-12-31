# MediBook 360 — Phase 11.2 Wave 2A Test Report

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Test Run ID:** **`707gK00001IXxpp`**  
**Command:** `sf apex run test --target-org MediBook360Org --test-level RunLocalTests --code-coverage --result-format human --wait 15`

---

## 1. Summary

| Metric | Value |
|---|---|
| Outcome | **Passed** |
| Actual Test Methods | **33 / 33 passing (100%)** |
| `@TestSetup` Methods | 7 (CLI reports `Tests Ran: 40` = 33 + 7) |
| Failures / Skipped | **0 / 0** |
| Test Execution Time | 17,105 ms (total 23,372 ms incl. setup) |
| **Org-Wide Code Coverage** | **`92%`** |

---

## 2. New Wave 2A Test Methods (`DoctorIdentityGuardrailsTest`)

| Test Method | Outcome | Verified Behavior |
|---|---|---|
| `testBlankAssignmentReassignmentAndClearing` | **Pass** | Multiple blank `User__c` allowed; assignment locks key; reassignment releases old key & locks new key; clearing releases key |
| `testDuplicateMappingRejectedAndMultipleBlanksAllowed` | **Pass** | Duplicate `User__c` mapping rejected with `StatusCode.DUPLICATE_VALUE` on unique `User_Id_Key__c` |
| `testInactiveUserBlockedAndAdminEditAllowed` | **Pass** | New and reassigned inactive `User__c` blocked by `Doctor_User_Must_Be_Active`; unrelated admin edit (`Active__c = false`) allowed; legitimate unmapping (`User__c = null`) allowed |
| `testBulkDoctorsBlankAndMapped` | **Pass** | Bulk 20-doctor insert (1 mapped, 19 blank) succeeds; duplicate update against bulk-inserted doctor rejected |

---

## 3. Existing Regression & Coverage

All 29 prior test methods passed with zero regressions (including `AppointmentBookingFlowActionTest` 3/3, `AppointmentTriggerHandlerTest` 3/3, `SlotServiceTest` 3/3, `LabResultResourceTest` 8/8, `MediBookFoundationTest` 5/5, `MediBookSharingSecurityTest` 3/3, `PinCodeQueueableTest` 4/4).

| Class / Trigger | Coverage |
|---|---|
| `MediBookConstants`, `MediBookSecurityUtil`, `MediBookSelectors`, `AppointmentTriggerHandler`, `AppointmentTrigger`, `LabResultResource` | **100%** |
| `SlotService` | **94%** |
| `AppointmentBookingService` | **92%** |
| `LabResultService`, `AppointmentBookingFlowAction` | **91%** |
| `PinCodeQueueable` | **89%** |
| `MediBookException` | 0% (empty exception subclass) |

---

## 4. Honest Limitations & Design Notes

- **FLS on `Doctor__c.User_Id_Key__c`:** Zero FLS was granted on `User_Id_Key__c` to stay strictly within Wave 2A's zero-FLS-change scope. Because the before-save Flow runs in system context and the database enforces `unique=true` regardless of FLS, the guardrail works everywhere; tests verify key behavior via `DUPLICATE_VALUE` / release assertions rather than direct SOQL on `User_Id_Key__c`.
- **Concurrency:** Salesforce enforces the unique index atomically at commit time (preventing duplicate committed rows even across concurrent saves). However, multi-transaction concurrent race testing cannot be executed inside a single synchronous `@IsTest` transaction.
