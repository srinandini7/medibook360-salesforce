# MediBook 360 — Phase 5.1 Test Report

**Date:** 2026-12-29  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`)  
**Test Run ID:** **`707gK00001IFt2zQAD`** (short: `707gK00001IFt2z`, separate post-deploy run at `2026-12-29T14:19:07Z–14:19:13Z`)  
**Outcome:** **PASSED (5/5 test methods, 0 failed, 0 skipped — plus 1 `@TestSetup` method `setupData`)**  
**Org-Wide Code Coverage:** **92%** (`38 / 41` executable lines across `ApexCodeCoverageAggregate`)

## Test Methods Executed (`MediBookFoundationTest`)

| Test Method | Outcome | Runtime (ms) |
| :--- | :---: | :---: |
| `testBulkLabOrderLookup` (200 records) | **Pass** | 1026 |
| `testExceptionAndConstants` | **Pass** | 19 |
| `testSecurityUtil` | **Pass** | 74 |
| `testSelectorsEmptyInputs` | **Pass** | 18 |
| `testSelectorsPositive` | **Pass** | 102 |

> **Reconciliation Note:** Salesforce records `@TestSetup` (`setupData`, `Pass`, `1626 ms`) as a 6th row in `ApexTestResult` and includes it in CLI `Tests Ran: 6`. Per `ApexTestRunResult`, actual `@IsTest` test methods = **5** (`MethodsEnqueued: 5`, `MethodsCompleted: 5`, `MethodsFailed: 0`, `TestTime: 1239 ms`). See [PHASE_5_1_TEST_RECONCILIATION_REPORT.md](PHASE_5_1_TEST_RECONCILIATION_REPORT.md).

## Coverage by Class

| Class | Coverage | Uncovered Lines | Notes |
| :--- | :---: | :--- | :--- |
| `MediBookConstants` | **100%** | — | All constants covered |
| `MediBookSelectors` | **100%** | — | All selector paths covered |
| `MediBookSecurityUtil` | **79%** | 15, 21, 27 | Insufficient-permission throw branches (will be covered via `System.runAs()` negative tests in Phase 5.4) |
| `MediBookException` | 0% | — | Empty `Exception` subclass (no executable body lines) |
