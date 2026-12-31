# MediBook 360 — Phase 4 Pre-Migration Audit

**Date:** 2026-12-29  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`, API `68.0`)  
**Status:** **PASS — Ready for Staged Delta Upserts**

## 1. Current Baseline Counts & Skillwallet Deltas

| Object API Name | Current Count | Target Count | Delta to Import | Existing External IDs |
| :--- | :---: | :---: | :---: | :--- |
| `Hospital__c` | **2** | **3** | **+1** | `HOSP-002`, `HOSP-003` |
| `Department__c` | **4** | **12** | **+8** | `DEPT-001` – `DEPT-004` |
| `Doctor__c` | **5** | **20** | **+15** | `MED-1001` – `MED-1005` |
| `Doctor_Schedule__c` | **10** | **80** | **+70** | `SCH-001` – `SCH-010` |
| `Lab_Test__c` | **10** | **25** *(provisional)* | **+15** *(prepared only)* | `LAB-001` – `LAB-010` |
| `Contact` *(Patient)* | **11** | TBD | **0** *(template only)* | *(not exported/modified)* |
| `Appointment__c` | 0 | — | 0 | — |
| `Lab_Order__c` | 0 | — | 0 | — |
| `Invoice__c` | 0 | — | 0 | — |
| `Invoice_Line__c` | 0 | — | 0 | — |
| `Consultation_Note__c` | 0 | — | 0 | — |
| `Payment__c` | 0 | — | 0 | — |

## 2. Existing Identifier & Format Alignment

- **Hospitals:** `HOSP-002` (`MediBook City Hospital`, Karnataka, India), `HOSP-003` (`MediBook Riverside Hospital`, Maharashtra, India).
- **Departments:** `DEPT-001`–`DEPT-004` mapped to `HOSP-002` and `HOSP-003`.
- **Doctors:** `MED-1001`–`MED-1005` (all `Active__c = true`).
- **Doctor Schedules:** `SCH-001`–`SCH-010` (recurring `Day_of_Week__c`, ISO UTC time `HH:mm:ss.000Z`, linked to `MED-1001`–`MED-1005`).
- **Lab Tests:** `LAB-001`–`LAB-010` (`Blood`, `Urine`, `Imaging`).

## 3. External ID & FLS Check

- Existing External IDs (`Hospital_Code__c`, `Department_Code__c`, `Medical_Registration_Number__c`, `Schedule_External_ID__c`, `Test_Code__c`, `Contact.Medical_Record_Number__c`, `Lab_Order__c.External_Lab_Reference__c`) and `Payment__c.Payment_Reference__c` are accessible to the deploying admin user.
- Newly added optional External IDs (`Appointment_Code__c`, `Invoice_Number__c`, `Line_Item_Code__c`) are not used in Phase 4 batches A–E (no FLS blocker for this migration).
- Note: Data Loader **GUI** is not executed headlessly; upserts in this phase use Salesforce CLI Bulk API 2.0 (`sf data upsert bulk`), while full Data Loader `.csv` mapping files and step-by-step instructions are generated under `data/mappings/`.
