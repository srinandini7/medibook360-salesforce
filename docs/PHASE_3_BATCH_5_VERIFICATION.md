# MediBook 360 — Phase 3 Batch 5 Verification Report

**Date:** 2026-12-29  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`, API `68.0`)  
**Verification Status:** **PASSED**

## 1. Record Count Preservation Check (Baseline vs Post-Deployment)

| Object API Name | Baseline Count | Post-Deploy Count | Delta | Result |
| :--- | :---: | :---: | :---: | :---: |
| `Hospital__c` | 2 | **2** | 0 | PASS |
| `Department__c` | 4 | **4** | 0 | PASS |
| `Doctor__c` | 5 | **5** | 0 | PASS |
| `Doctor_Schedule__c` | 10 | **10** | 0 | PASS |
| `Appointment__c` | 0 | **0** | 0 | PASS |
| `Lab_Test__c` | 10 | **10** | 0 | PASS |
| `Lab_Order__c` | 0 | **0** | 0 | PASS |
| `Invoice__c` | 0 | **0** | 0 | PASS |
| `Invoice_Line__c` | 0 | **0** | 0 | PASS |
| `Consultation_Note__c` | 0 | **0** | 0 | PASS |
| `Contact` *(Patient)* | 11 | **11** | 0 | PASS |
| `Payment__c` *(New)* | N/A | **0** | — | PASS |
| **Total Original Records** | **42** | **42** | **0** | **100% PRESERVED** |

## 2. External ID Verification (All 11 Verified)

| Object.Field | `externalId` | `unique` | `caseSensitive` | Verified Via |
| :--- | :---: | :---: | :---: | :--- |
| `Hospital__c.Hospital_Code__c` | `true` | `true` | `false` | `sobject describe` |
| `Department__c.Department_Code__c` | `true` | `true` | `false` | `sobject describe` |
| `Doctor__c.Medical_Registration_Number__c` | `true` | `true` | `false` | `sobject describe` |
| `Doctor_Schedule__c.Schedule_External_ID__c` | `true` | `true` | `false` | `sobject describe` |
| `Contact.Medical_Record_Number__c` | `true` | `true` | `false` | `sobject describe` |
| `Lab_Test__c.Test_Code__c` | `true` | `true` | `false` | `sobject describe` |
| `Lab_Order__c.External_Lab_Reference__c` | `true` | `true` | `false` | `sobject describe` |
| `Payment__c.Payment_Reference__c` | `true` | `true` | `false` | `sobject describe` |
| `Appointment__c.Appointment_Code__c` | `true` | `true` | `false` | Metadata retrieve (`recovery-verify/`) |
| `Invoice__c.Invoice_Number__c` | `true` | `true` | `false` | Metadata retrieve (`recovery-verify/`) |
| `Invoice_Line__c.Line_Item_Code__c` | `true` | `true` | `false` | Metadata retrieve (`recovery-verify/`) |

> **FLS Observation:** The 3 new optional External ID fields (`Appointment_Code__c`, `Invoice_Number__c`, `Line_Item_Code__c`) did not appear in `sobject describe` for the admin user because optional newly deployed fields default to no FLS until explicitly granted via Permission Set / Profile. Metadata retrieve confirmed all 3 are live with `externalId: true`, `unique: true`, and `caseSensitive: false`.

## 3. Rules, Security & App Verification

- **Duplicate Rules:** `Contact.Patient_Duplicate_Alert` (preserved, Active) + `Doctor__c.Doctor_Duplicate_Alert` (new, Active).
- **Permission Sets (4):** `MediBook_Hospital_Administrator`, `MediBook_Receptionist`, `MediBook_Doctor`, `MediBook_Billing_Staff`.
- **Custom Application:** `MediBook_360` verified live.
