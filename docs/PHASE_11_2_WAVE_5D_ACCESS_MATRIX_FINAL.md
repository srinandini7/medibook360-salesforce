# MediBook 360 — Phase 11.2 Wave 5D: Final Access Matrix

**Date:** 2026-12-31

---

| Object | Live OWD | Hospital Admin | Receptionist (H1/H2/H3) | Doctor | Billing Staff (H1/H2/H3) |
|---|---|---|---|---|---|
| `Hospital__c` | `ReadWrite` | Full (`modifyAll`) | `R` | `R` | `R` |
| `Department__c` | `ControlledByParent` | Full (`modifyAll`) | `R` | `R` | `R` |
| `Doctor__c` | `ReadWrite` | Full (`modifyAll`) | `R` | `R` | `R` |
| `Doctor_Schedule__c` | `ControlledByParent` | Full (`modifyAll`) | `R` | `R/E` | **None** |
| `Lab_Test__c` | `ReadWrite` | Full (`modifyAll`) | `R` | `R` | `R` |
| `Contact` | `Private` | `R/C/E` (`viewAll`) | Own + hospital group `Edit` (`No Allergies__c`) | `R` (`Allergies__c` `R/E`) | Own + hospital group `Read` (`No Allergies__c`) |
| `Appointment__c` | `Private` | `R/C/E` (`viewAll`) | Own + hospital group `Edit` | Own assigned `Edit` (`Assigned_Doctor__c`) | Hospital group `Read` |
| `Consultation_Note__c` | `Private` | `R` (`viewAll`, no edit) | **None** | Assigned via `Appointment__r` (`Edit`) | **None** |
| `Lab_Order__c` | `ControlledByParent` | `R/C/E` (`viewAll`) | **None** | Follows `Appointment__c` | `R` (follows `Appointment__c`) |
| `Invoice__c` | `Private` | `R/C/E` (`viewAll`) | **None** | **None** | Own + hospital group `Edit` |
| `Invoice_Line__c` | `ControlledByParent` | `R/C/E` (`viewAll`) | **None** | **None** | Follows `Invoice__c` (`Edit`) |
| `Payment__c` | `Private` | `R/C/E` (`viewAll`) | **None** | **None** | Own + hospital group `Edit` |
