# Phase 5.6 — R3 Doctor Utilisation by Weekday

- **API Name:** `MediBook_Operations/R3_Doctor_Utilisation_by_Weekday`
- **Format:** Matrix (`Doctor__c` rows × `Start__c` Day columns, `THIS_MONTH`, `Status__c = Completed`).
- **Platform Limitation:** Native Salesforce Date grouping displays calendar dates rather than weekday names (`Mon`–`Sun`). Weekday name grouping requires an optional custom formula field on `Appointment__c` (not added without approval).
