# MediBook 360 — Phase 5.1 Test Execution Reconciliation Report

**Audit Date:** 2026-12-29  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`, API `68.0`)  
**Git Branch:** `phase-3-option-a-deployment` (preserved baseline commit `7724eef`)  
**Code Changes Made:** **None** (no redeployment required)

---

## 1. Original Discrepancy

Earlier Phase 5.1 reporting stated both *"5/5 tests passing"* and *"6/6 with `@TestSetup`"*.

## 2. Actual Salesforce Tooling API Evidence

### `ApexTestRunResult` — Job `707gK00001IFt2zQAD`

| Field | Value |
| :--- | :--- |
| `AsyncApexJobId` | `707gK00001IFt2zQAD` (short: `707gK00001IFt2z`) |
| `Status` | `Completed` |
| `ClassesEnqueued` / `ClassesCompleted` | `1` / `1` (`MediBookFoundationTest`) |
| `MethodsEnqueued` / `MethodsCompleted` | **`5` / `5`** |
| `MethodsFailed` | **`0`** |
| `TestTime` (ms) | `1239` (excludes `1626 ms` `@TestSetup`) |
| `StartTime` | `2026-12-29T14:19:07.000+0000` |
| `EndTime` | `2026-12-29T14:19:13.000+0000` |

### `ApexTestResult` — All 6 Rows Returned

| Result ID | Method Name | Classification | Outcome | Runtime (ms) | Timestamp (UTC) |
| :--- | :--- | :--- | :---: | :---: | :--- |
| `07MgK00000DU7SnUAL` | `setupData` | **`@TestSetup` (NOT a test method)** | `Pass` | 1626 | `2026-12-29T14:19:11.000Z` |
| `07MgK00000DU7SoUAL` | `testBulkLabOrderLookup` | `@IsTest` Method (1/5) | `Pass` | 1026 | `2026-12-29T14:19:12.000Z` |
| `07MgK00000DU7SpUAL` | `testExceptionAndConstants` | `@IsTest` Method (2/5) | `Pass` | 19 | `2026-12-29T14:19:12.000Z` |
| `07MgK00000DU7SqUAL` | `testSecurityUtil` | `@IsTest` Method (3/5) | `Pass` | 74 | `2026-12-29T14:19:12.000Z` |
| `07MgK00000DU7SrUAL` | `testSelectorsEmptyInputs` | `@IsTest` Method (4/5) | `Pass` | 18 | `2026-12-29T14:19:12.000Z` |
| `07MgK00000DU7SsUAL` | `testSelectorsPositive` | `@IsTest` Method (5/5) | `Pass` | 102 | `2026-12-29T14:19:13.000Z` |

## 3. Root Cause of the Discrepancy

- **Actual `@IsTest` test methods:** **5** (`5` passed, `0` failed, `0` skipped/aborted).
- **`@TestSetup` row:** `setupData` is recorded as a 6th row in `ApexTestResult` and counted in `sf apex run test`'s `Tests Ran: 6` summary, which is why the earlier note said *"6/6 with `@TestSetup`"*.
- **Deployment vs Test Run Timing:** Test Run `707gK00001IFt2zQAD` (`14:19:07Z–14:19:13Z`) was a **separate** `sf apex run test` invocation executed immediately after Production Deploy `0AfgK00000gPFN4SAO` (`14:18:46Z–14:18:58Z`). Both runs executed `MediBookFoundationTest` and passed **5/5** test methods.

## 4. Live Code Coverage Verification (`ApexCodeCoverageAggregate` & `ApexOrgWideCoverage`)

| Class | Covered | Uncovered | Percent | Included in Org-Wide? |
| :--- | :---: | :---: | :---: | :---: |
| `MediBookConstants` | 2 | 0 | **100%** | Yes |
| `MediBookSelectors` | 25 | 0 | **100%** | Yes |
| `MediBookSecurityUtil` | 11 | 3 | **79%** | Yes *(3 negative throw lines deferred to Phase 5.4 `System.runAs()` tests)* |
| `MediBookException` | 0 | 0 | **0% (N/A)** | Yes *(0 executable lines)* |
| `TestDataFactory` | — | — | N/A | **No** (`@IsTest` class) |
| `MediBookFoundationTest` | — | — | N/A | **No** (`@IsTest` class) |
| **Org-Wide Coverage** | **38** | **3** | **92%** | `ApexOrgWideCoverage.PercentCovered = 92` (`38/41 = 92.68%`) |

## 5. Deployment Verification (`sf project deploy report`)

| Deployment | Job ID | `checkOnly` | Status | Components | Component Errors | Tests Completed / Total | Test Errors | Completed (UTC) |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| Dry-Run | `0AfgK00000gPBzOSAW` | `true` | `Succeeded` | 6 | 0 | **5 / 5** | 0 | `2026-12-29T14:17:56Z` |
| Production | `0AfgK00000gPFN4SAO` | `false` | `Succeeded` | 6 | 0 | **5 / 5** | 0 | `2026-12-29T14:18:58Z` |

## 6. Conclusion

All Phase 5.1 deliverables, deployments, and test counts are verified accurate: **5 actual `@IsTest` methods (5 passed, 0 failed, 0 skipped)** plus **1 `@TestSetup` method (`setupData`)**, **92% org-wide coverage**, zero defects, and no redeployment needed.
