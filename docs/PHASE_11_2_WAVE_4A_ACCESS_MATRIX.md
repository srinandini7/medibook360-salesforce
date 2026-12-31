# MediBook 360 — Phase 11.2 Wave 4A: Persona Access Matrix

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Status:** **DESIGN ONLY — NO LIVE CHANGES**

---

| Object | OWD | Doctor (`MediBook_Doctor`) | Hospital Admin (`MediBook_Hospital_Administrator`) | Receptionist (`MediBook_Receptionist`) | Billing Officer (`MediBook_Billing_Staff`) |
|---|---|---|---|---|---|
| `Appointment__c` | `Private` | **Own assigned only** (`Edit` via `Assigned_Doctor__c` share; `Read` on `Hospital__c`/`Department__c`/`Appointment_Code__c`) | **All** (`viewAllRecords=true`, `R/C/E`, no delete) | Booking scope *(Wave 5 sharing rule)*; `R/C/E` on `Hospital__c`/`Department__c` | Read-only linkage *(Wave 5 sharing rule)* |
| `Consultation_Note__c` | `Private` | **Own/assigned appointment notes only** (`Edit` via `Assigned_Doctor__c` share) | **Read-only** (`viewAllRecords=true`, no Create/Edit/Delete) | **None** (PermSet blocked) | **None** (PermSet blocked) |
| `Lab_Order__c` | `ControlledByParent` (`Appointment__c`) | Follows assigned `Appointment__c` | All (`viewAllRecords=true`) | **None** | Read-only *(follows `Appointment__c`)* |
| `Contact` (Patient) | `Private` | Own/future shared patients (`Allergies__c` editable) | All (`viewAllRecords=true`) | Registration scope *(Wave 5)* | Read + insurance edit *(Wave 5)* |
| `Invoice__c` | `Private` | **None** | All (`viewAllRecords=true`) | **None** | `R/C/E` *(Wave 5)* |
| `Invoice_Line__c` | `ControlledByParent` (`Invoice__c`) | **None** | All (`viewAllRecords=true`) | **None** | Follows `Invoice__c` |
| `Payment__c` | `Private` | **None** | All (`viewAllRecords=true`) | **None** | `R/C/E` *(Wave 5)* |
| `Hospital__c` / `Department__c` / `Lab_Test__c` | `ReadWrite` / `ControlledByParent` | Read-only | Full CRUD (`modifyAllRecords`) | Read-only | Read-only |
| `Doctor__c` / `Doctor_Schedule__c` | `ReadWrite` / `ControlledByParent` | Read `Doctor__c`; Edit `Doctor_Schedule__c` *(future isolation pending)* | Full CRUD (`modifyAllRecords`) | Read-only | Read-only on `Doctor__c` |

*Note:* Wave 4B implements **Doctor row-level sharing** for `Appointment__c` and `Consultation_Note__c` only. Receptionist and Billing cross-record sharing rules remain deferred to **Wave 5**.
