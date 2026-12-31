# MediBook 360 — Phase 11.2 Exact Before/After Change Plan

*(PROPOSED ONLY — NOT DEPLOYED)*

| Component | Current Value | Proposed Value | Risk | Validation | Rollback |
| :--- | :--- | :--- | :---: | :--- | :--- |
| `Appointment__c` OWD | `ReadWrite` | `Private` | High | `MediBookSharingSecurityTest` | Revert OWD to `ReadWrite` |
| `Consultation_Note__c` OWD | `ReadWrite` | `Private` | High | Negative Doctor B test | Revert OWD to `ReadWrite` |
| `Contact` OWD | `ReadWrite` | `Private` | High | Receptionist booking test | Revert OWD to `ReadWrite` |
| `Invoice__c` OWD | `ReadWrite` | `Private` | High | Billing Staff test | Revert OWD to `ReadWrite` |
| `Hospital__c`/`Doctor__c`/`Lab_Test__c` OWD | `ReadWrite` | `PublicReadOnly` | Low | Selector/Flow smoke test | Revert to `ReadWrite` |
| `MediBook_Hospital_Administrator` PermSet | Missing 6 FLS rows | Add R/E on 6 pending fields | Low | `AppointmentBookingFlowActionTest` | Remove `fieldPermissions` |
| `MediBook_Receptionist` PermSet | Missing `Hospital__c`/`Department__c` | Add R/E on `Appointment__c.Hospital__c`, `Department__c`, R on `Appointment_Code__c` | Low | Receptionist Flow test | Remove `fieldPermissions` |
| `MediBook_Billing_Staff` PermSet | Missing 3 FLS rows | Add R/E on `Invoice_Number__c`, `Line_Item_Code__c`, `Payment__c.Status__c` | Low | Billing test | Remove `fieldPermissions` |
| `AppointmentTriggerHandler` (`after`) | No Apex sharing | Add Apex share for `Doctor__r.User__c` | Med | Doctor A/B isolation test | Deactivate share helper |
