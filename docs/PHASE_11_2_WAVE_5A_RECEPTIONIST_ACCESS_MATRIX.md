# MediBook 360 — Phase 11.2 Wave 5A: Receptionist Access Matrix

**Date:** 2026-12-31  
**Status:** **DESIGN ONLY — NO LIVE CHANGES**

---

| Object | OWD | PermSet CRUD (`MediBook_Receptionist`) | Record-Level Access (Wave 5B Target) | FLS Notes | Hospital Boundary |
|---|---|---|---|---|---|
| `Hospital__c` | `ReadWrite` | `R` | All active hospitals (catalog) | Read directory info | Shared catalog |
| `Department__c` | `ControlledByParent` | `R` | Follows `Hospital__c` | Read catalog | Shared catalog |
| `Doctor__c` | `ReadWrite` | `R` | All doctors (booking selection) | Read catalog; hide internal keys | Shared catalog |
| `Doctor_Schedule__c` | `ControlledByParent` | `R` | Follows `Doctor__c` | Read availability | Shared catalog |
| `Lab_Test__c` | `ReadWrite` | `R` | All lab tests | Read catalog | Shared catalog |
| `Contact` (Patient) | `Private` | `R/C/E` (no Delete) | Own created patients + **Hospital-group owner-based share** (or cross-hospital lookup if patient visits multiple facilities) | Wave 1 + `Emergency_Contact_Name__c`, `Insurance_Provider__c`, `Insurance_Policy_Number__c` (`R/E`); **no `Allergies__c`** | Owner-based group per hospital |
| `Appointment__c` | `Private` | `R/C/E` (no Delete) | Own created + **same-hospital Receptionist group (`ReadWrite`)** | `Hospital__c`/`Department__c` (`R/E`); `Appointment_Code__c` (`R`) | Strict: `HOSP-001` / `HOSP-002` / `HOSP-003` |
| `Consultation_Note__c` | `Private` | **None** | **None** | **None** | Blocked (CRUD + OWD) |
| `Lab_Order__c` | `ControlledByParent` | **None** | **None** | **None** | Blocked (CRUD) |
| `Invoice__c` | `Private` | **None** | **None** | **None** | Blocked (CRUD + OWD) |
| `Invoice_Line__c` | `ControlledByParent` | **None** | **None** | **None** | Blocked (CRUD) |
| `Payment__c` | `Private` | **None** | **None** | **None** | Blocked (CRUD + OWD) |

*(Note: Cross-owner double-booking & slot occupancy are already enforced safely by `MediBookOccupancyHelper` [`SEC-AUD-01/02`] without exposing other hospitals' patient records!)*
