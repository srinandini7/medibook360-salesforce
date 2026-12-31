# MediBook 360 — Revised Data Migration Plan (Option A)

> **Status:** Design Only. Zero CSV imports have been executed. All 42 existing records remain untouched.

## 1. Gap Analysis: Existing Records vs Skillwallet Targets

| Object | Target (Skillwallet) | Currently in Org | Delta to Import Later | Existing Upsert Key | Parent External ID Link |
| :--- | :---: | :---: | :---: | :--- | :--- |
| `Hospital__c` | **3** | **2** (`HOSP-002`, `HOSP-003`) | **+1** *(e.g. `HOSP-001`)* | `Hospital_Code__c` | None |
| `Department__c` | **12** | **4** (`DEPT-001`–`004`) | **+8** | `Department_Code__c` | `Hospital__r.Hospital_Code__c` |
| `Doctor__c` | **20** | **5** (`MED-1001`–`1005`) | **+15** | `Medical_Registration_Number__c` | `Department__r.Department_Code__c` |
| `Doctor_Schedule__c` | **80** | **10** | **+70** | `Schedule_External_ID__c` | `Doctor__r.Medical_Registration_Number__c` |
| `Lab_Test__c` | **25*** | **10** | **+15*** | `Test_Code__c` | None |
| `Contact` *(Patient)* | TBD | **11** | TBD | `Medical_Record_Number__c` | None |

*\*Confirm exact Lab Test count (25) against complete Skillwallet assignment.*

## 2. Import Dependency Sequence (Additive Upserts Only)

1. **`Hospital__c`** — Upsert on `Hospital_Code__c` (do not overwrite `HOSP-002`, `HOSP-003` unless intended).
2. **`Department__c`** — Upsert on `Department_Code__c`; link via `Hospital__r.Hospital_Code__c`.
3. **`Doctor__c`** — Upsert on `Medical_Registration_Number__c`; link via `Department__r.Department_Code__c`.
4. **`Doctor_Schedule__c`** — **Data Loader** Upsert on `Schedule_External_ID__c`; link via **`Doctor__r.Medical_Registration_Number__c`**.
5. **`Lab_Test__c`** — Upsert on `Test_Code__c`.
6. **`Contact` *(Patient)*** — Upsert on `Medical_Record_Number__c` (verify `Contact.Patient_Duplicate_Alert` behavior first).

## 3. Existing Duplicate Rule Preservation

- `Contact.Patient_Duplicate_Alert` already exists in `MediBook360Org`.
- Before creating or activating any new duplicate/matching rule on `Contact`, retrieve its exact XML metadata via `sf project retrieve start` (during Phase 3 execution approval) to confirm its `IsActive`, `ActionOnInsert`, and matching criteria.
- Add Matching/Duplicate Rules for `Doctor__c` (`Medical_Registration_Number__c`) and `Hospital__c` (`Name` + `State__c`) only after confirming no conflict with existing rules.
