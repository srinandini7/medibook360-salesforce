# Phase 10 — Remediation Roadmap (Read-Only Recommendations)
| Finding | Severity | Component | Recommended Fix | Approval Needed? |
| :--- | :---: | :--- | :--- | :---: |
| `SEC-01` | **HIGH** | `Appointment__c`, `Consultation_Note__c`, `Contact`, `Invoice__c` OWD | Change OWD to `Private` + add Criteria Sharing / Apex Managed Sharing for Doctors | **Yes** |
| `INT-01` | **HIGH** | US-03 Trainer Bug Pack | Supply trainer Git URL, deploy to sandbox, capture `ApexLog` + RCA | External input |
| `INT-02` | **HIGH** | `slotPicker` → `Appointment__c` | Create Screen Flow wiring `selectedSlotStart` to Create Records + manual UI test | **Yes** |
| `SEC-02` | **MEDIUM** | Pending FLS | Grant FLS on `Appointment_Code__c`, `Invoice_Number__c`, `Line_Item_Code__c`, `Payment__c.Status__c` | **Yes** |
| `RPT-01` | **MEDIUM** | Reports R2/R3/R4/R6 + Sub | Complete UI formulas/buckets/Joined block; confirm Billing Officer user | **Yes** |
| `INT-03` | **MEDIUM** | `PinCodeQueueable` | Configure `Postal_PIN_API` Named Credential | **Yes** |
| `QA-01` | **MEDIUM** | `LabResultResource` | Execute live Workbench/Postman OAuth demo with synthetic Lab Order | Manual step |
| `DATA-01` | **LOW** | `Lab_Test__c` | Confirm target count (`25` vs `10`) before importing `LAB-011`–`LAB-025` | Confirmation |
| `QA-02` | **LOW** | `slotPicker` Jest | Install `node_modules` locally if automated Jest tests are desired | Optional |
