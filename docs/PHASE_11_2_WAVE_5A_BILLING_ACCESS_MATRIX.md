# MediBook 360 — Phase 11.2 Wave 5A: Billing Access Matrix

**Date:** 2026-12-31  
**Status:** **DESIGN ONLY — NO LIVE CHANGES**

---

| Object | OWD | PermSet CRUD (`MediBook_Billing_Staff`) | Record-Level Access (Wave 5B Target) | FLS Notes (Wave 1 Preserved) | Hospital Boundary |
|---|---|---|---|---|---|
| `Invoice__c` | `Private` | `R/C/E` (no Delete) | Own + **same-hospital Billing group (`ReadWrite`)** | `Invoice_Number__c` (`R/E`) preserved | Strict: `HOSP-001` / `HOSP-002` / `HOSP-003` |
| `Invoice_Line__c` | `ControlledByParent` (`Invoice__c`) | `R/C/E` (no Delete) | **Inherits `Invoice__c`** | `Line_Item_Code__c` (`R/E`) preserved | Follows `Invoice__c` |
| `Payment__c` | `Private` | `R/C/E` (no Delete) | Own + **same-hospital Billing group (`ReadWrite`)** *(requires `Hospital_Code_Key__c` or Apex share via `Invoice__r.Hospital__c`)* | `Status__c` (`R/E`), `Transaction_Id__c` (`R/E`) preserved | Strict via parent `Invoice__c` |
| `Contact` (Patient) | `Private` | `R` (no Create/Delete) | Read-only sharing for billed patients / Billing group | `Insurance_Provider__c` (`R/E`), `Insurance_Policy_Number__c` (`R/E`); **no `Allergies__c`** | Read-only for billing context |
| `Appointment__c` | `Private` | `R` (no Create/Edit/Delete) | Same-hospital Billing group **`Read`-only** (invoice linkage) | `Appointment_Code__c`, `Hospital__c`, `Department__c` (`R` only) | Strict: `HOSP-001` / `HOSP-002` / `HOSP-003` |
| `Hospital__c` / `Department__c` / `Doctor__c` / `Lab_Test__c` | `ReadWrite` / `ControlledByParent` | `R` | Read-only catalog | Read-only | Shared catalog |
| `Lab_Order__c` | `ControlledByParent` | `R` | Follows `Appointment__c` **`Read`-only** | Billing line verification only | Follows `Appointment__c` |
| `Consultation_Note__c` | `Private` | **None** | **None** | **None** | Blocked (CRUD + OWD) |
