# MediBook 360 — Phase 5 Security & Test Strategy

**Status:** Planning Only — Not Implemented.

## 1. Security Enforcement Checklist

- **Apex Sharing:** Every controller, service, and selector declares `with sharing`.
- **SOQL / DML:** Use `WITH USER_MODE` and `AccessLevel.USER_MODE` (or `Security.stripInaccessible`).
- **Sensitive Data Isolation:**
  - `Consultation_Note__c` and `Contact.Allergies__c` → **Doctor** & **Admin** (read-only for Admin) only; **blocked** from Receptionist and Billing Staff.
  - `Invoice__c`, `Invoice_Line__c`, `Payment__c`, `Payment__c.Transaction_Id__c` → **Billing Staff** & **Admin** only; **blocked** from Doctor and Receptionist.
- **FLS Update Prerequisite:** Before Phase 5 tests run as non-admin personas, grant explicit Permission Set FLS for any newly added Phase 3 optional fields (`Appointment_Code__c`, `Invoice_Number__c`, `Line_Item_Code__c`, etc.) that the controllers expose.
- **No Secrets / No PII:** Zero hardcoded credentials, tokens, or real patient info in Apex, LWCs, Flows, or test classes.

## 2. Test Strategy

- **Minimum Coverage:** Target **>= 85%** overall and per class (above 75% Salesforce minimum).
- **Mandatory Test Categories:**
  1. Positive business paths (book, reschedule, cancel, order lab, invoice, partial + full payment).
  2. Negative & validation rule tests (negative fee/price, invalid schedule/appointment times, zero payment, overpayment, invalid parent).
  3. Conflict prevention (overlapping doctor appointments, overlapping patient appointments, break-window violation).
  4. Bulk tests (**200 records** per service method without hitting SOQL/DML limits).
  5. Security persona tests using `System.runAs()` for `MediBook_Hospital_Administrator`, `MediBook_Receptionist`, `MediBook_Doctor`, and `MediBook_Billing_Staff` (subject to Developer Edition license availability).
  6. Regression check ensuring `Populate_Patient_DOB_Match_Key` and `Contact.Patient_Duplicate_Alert` continue working seamlessly.
