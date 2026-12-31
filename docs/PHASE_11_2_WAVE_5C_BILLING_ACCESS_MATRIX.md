# MediBook 360 — Phase 11.2 Wave 5C Billing Access Matrix

**Date:** 2026-12-31

---

| Object | OWD | PermSet CRUD (`MediBook_Billing_Staff`) | Sharing Access (Wave 5B/5C) | Verified Restrictions |
|---|---|---|---|---|
| `Appointment__c` | `Private` | `R` | Same-hospital Reception → Billing (`Read`) | Cross-hospital blocked; no Edit |
| `Contact` | `Private` | `R` | Same-hospital Reception → Billing (`Read`) | `Allergies__c` FLS **denied** |
| `Invoice__c` | `Private` | `R/C/E` | Same-hospital Billing (`Edit`) | Cross-hospital & Admin-owned blocked |
| `Invoice_Line__c` | `ControlledByParent` | `R/C/E` | Inherits `Invoice__c` (`Edit`) | Cross-hospital blocked |
| `Payment__c` | `Private` | `R/C/E` | Same-hospital Billing (`Edit`) | Cross-hospital blocked |
| `Consultation_Note__c` | `Private` | **None** | **None** | CRUD + OWD blocked |
| `Doctor_Schedule__c` | `ControlledByParent` | **None** | **None** | CRUD blocked |
| `Hospital__c` / `Department__c` / `Doctor__c` / `Lab_Test__c` | `ReadWrite` / `ControlledByParent` | `R` | Read-only catalog | No Edit |
