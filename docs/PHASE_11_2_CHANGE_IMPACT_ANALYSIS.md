# MediBook 360 — Phase 11.2 Change Impact Analysis

| Change | Impact on Existing Flows / Apex / Reports / Dashboards |
| :--- | :--- |
| `Appointment__c` OWD → `Private` | **Requires** Apex/criteria sharing BEFORE removing broad access, otherwise Doctors/Receptionists lose visibility. `MediBook Operations Command Centre` (`LoggedInUser`) will automatically scope counts per user. `AppointmentBookingService` conflict checks remain safe (system-context post-lock). |
| `Consultation_Note__c` OWD → `Private` | Isolates clinical notes strictly to author/assigned Doctor and Admin (`View All`). |
| `Contact` OWD → `Private` | Requires Receptionist/Billing sharing rule so intake and invoicing keep working. |
| `Invoice__c` OWD → `Private` | Requires Billing Staff sharing rule (`Invoice_Line__c` inherits). |
| FLS grants (6 fields) | Enables `AppointmentBookingFlowAction` to populate `Hospital__c`/`Department__c` automatically and `TestDataFactory` to set `Invoice_Number__c`, `Line_Item_Code__c`, and `Payment__c.Status__c`. |
