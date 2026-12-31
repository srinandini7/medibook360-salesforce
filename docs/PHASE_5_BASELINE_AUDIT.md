# MediBook 360 — Phase 5.0 Baseline Audit

**Date:** 2026-12-29  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`, API `68.0`)  
**Git Branch:** `phase-3-option-a-deployment`  
**Working Tree:** Clean prior to Phase 5.0  
**Status:** **PASS — Verified Live Baseline**

## 1. Live Record Counts

| Object | Count |
| :--- | :---: |
| `Hospital__c` | **3** |
| `Department__c` | **12** |
| `Doctor__c` | **20** |
| `Doctor_Schedule__c` | **80** |
| `Lab_Test__c` | **10** *(+15 held in `data/import/lab_tests_delta.csv`)* |
| `Contact` *(Patient)* | **11** |
| `Appointment__c` | **0** |
| `Lab_Order__c` | **0** |
| `Invoice__c` | **0** |
| `Invoice_Line__c` | **0** |
| `Consultation_Note__c` | **0** |
| `Payment__c` | **0** |

## 2. Existing Automation, Rules & Security

- **Custom Apex Classes:** **0** (4 managed `devedapp__*` classes only)
- **Apex Triggers:** **0**
- **Flows (2):** `Populate_Patient_DOB_Match_Key` *(preserved)*, `sfdc_default_ReportExport_Protection_Flow`
- **Duplicate Rules:** `Contact.Patient_Duplicate_Alert` (`Active`), `Doctor__c.Doctor_Duplicate_Alert` (`Active`)
- **Permission Sets (4):** `MediBook_Hospital_Administrator`, `MediBook_Receptionist`, `MediBook_Doctor`, `MediBook_Billing_Staff`
- **FLS Review Items (NOT modified in Phase 5.1 — awaiting approval):**
  - `Appointment__c.Appointment_Code__c`
  - `Invoice__c.Invoice_Number__c`
  - `Invoice_Line__c.Line_Item_Code__c`

## 3. User Licenses Available (US-02 Test Feasibility)

| License | Total | Used | Status |
| :--- | :---: | :---: | :---: |
| `Salesforce Platform` | **6** | **0** | Active *(ready for Platform-licensed doctor test)* |
| `Salesforce` | **4** | **2** | Active |

## 4. Verified Picklist Values

- `Lab_Order__c.Status__c`: `[Ordered, Sample Collected, Result Ready, Cancelled]`
- `Appointment__c.Status__c`: `[Booked, Checked-in, Completed, Cancelled, No-show]`
- `Appointment__c.Type__c`: `[New, Follow-up, Teleconsultation]`
- `Contact.PIN_Lookup_Status__c`: `[Success, Not Found, Failed]`
- `Invoice__c.Status__c`: `[Draft, Issued, Paid, Cancelled]`
