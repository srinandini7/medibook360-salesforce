# MediBook 360 — Phase 3 Batch 3 Report

**Date:** 2026-12-29  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`)  
**Dry-Run Validation Deploy ID:** `0AfgK00000gP9vxSAC` (**Succeeded**, 14/14)  
**Production Deploy ID:** `0AfgK00000gPA7FSAW` (**Succeeded**, 14/14)  
**Elapsed Time:** 3.25s

## Preserved Existing Rules

- `Contact.Patient_Mobile_DOB_Matching` (**Active**, untouched)
- `Contact.Patient_Duplicate_Alert` (**Active**, `Allow` + `Alert` + `Report`, untouched)

## Deployed Validation Rules (11 Active)

1. `Hospital__c.Valid_Bed_Capacity`
2. `Doctor__c.Non_Negative_Consultation_Fee`
3. `Doctor__c.Require_Medical_Reg_Number`
4. `Doctor_Schedule__c.Valid_Schedule_Times`
5. `Doctor_Schedule__c.Capacity_Not_Exceeded`
6. `Appointment__c.Valid_Appointment_Times`
7. `Lab_Test__c.Non_Negative_Price`
8. `Lab_Order__c.Non_Negative_Order_Price`
9. `Invoice__c.Valid_Due_Date`
10. `Invoice_Line__c.Positive_Quantity`
11. `Payment__c.Positive_Payment_Amount`

## Deployed Matching & Duplicate Rules (2 Active)

- `Doctor__c.Doctor_RegNo_Matching` (`Medical_Registration_Number__c`, Exact, `NullNotAllowed`, `Active`)
- `Doctor__c.Doctor_Duplicate_Alert` (`Allow` + `Alert` + `Report`, `EnforceSharingRules`, `Active`)
