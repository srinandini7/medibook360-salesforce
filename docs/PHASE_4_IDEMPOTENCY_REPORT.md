# MediBook 360 — Phase 4 Idempotency & Duplicate Prevention Report

**Date:** 2026-12-29  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`)

## Test Results

| Test | Scenario | Bulk Job ID | Result | Evidence |
| :--- | :--- | :--- | :---: | :--- |
| **Test 1** | Initial Upsert (`doctor_schedules_delta.csv`, 70 rows) | `750gK00000tntWoQAI` | **PASS** | 70 succeeded, 0 failed; count 10 → **80**. |
| **Test 2** | Re-Import Idempotency (identical `doctor_schedules_delta.csv`, 70 rows) | `750gK00000to9BkQAI` | **PASS** | 70 succeeded, 0 failed; count remained exactly **80** (0 duplicates created). |
| **Test 3** | Existing External ID Matching | Covered by Test 2 | **PASS** | All 70 existing `Schedule_External_ID__c` values matched in-place without duplication. |
| **Test 4** | Invalid Parent External ID (`SCH-BAD-TEST` → `MED-NONEXISTENT-9999`) | `750gK00000toGjSQAU` | **PASS** | 0 succeeded, **1 failed safely**; count remained exactly **80** (no orphan created). |
| **Test 5** | Duplicate Detection Rules Active | Verified Phase 3/4 | **PASS** | `Contact.Patient_Duplicate_Alert` (`Active`) & `Doctor__c.Doctor_Duplicate_Alert` (`Active`) intact and non-blocking for valid External ID upserts. |

## Note on Tooling

Upserts in this automated session were executed via Salesforce CLI Bulk API 2.0 (`sf data upsert bulk`), which uses the exact same External ID upsert and parent-relationship semantics as Salesforce Data Loader. Full Data Loader GUI mapping CSVs and step-by-step instructions are saved under `data/mappings/` (`*_mapping.csv` and `DATA_LOADER_GUIDE.md`).
