# MediBook 360 — Phase 5.6 Data Model Mapping

- `Appointment__c` → `Lab_Order__c` via `Lab_Orders__r` (`outerJoin: true` includes Appointments without Lab Orders).
- `Invoice__c` → `Invoice_Line__c` via `Invoice_Lines__r` (`outerJoin: true`).
- `Doctor__c` → `Appointment__c` via `Appointments__r` (`outerJoin: true` includes Doctors without Appointments).
- Zero schema changes or new formula fields added.
