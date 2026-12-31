# MediBook 360 — Phase 5.7 Dashboard Filters
- **Hospital Filter (Deployed on all 7 components):** Real live org names (`MediBook City Hospital`, `MediBook Eastern Hospital`, `MediBook Riverside Hospital`) — zero hardcoded IDs.
  - `Appointment__c` components → `Appointment__c.Hospital_Name__c`
  - `D2` (`Appointments_with_Lab_Orders__c`) → `Appointment__c$Hospital_Name__c`
  - `Invoice__c` components → `Invoice__c.Hospital__c`
- **Department Filter Limitation (Honest Note):** Metadata API requires every component to map every declared filter to a real column. Because `Invoice__c` has **no** direct `Department__c` field, adding a bogus mapping was rejected. Department filtering requires either adding an approved formula field on `Invoice__c` or scoping a separate dashboard to `Appointment__c`-based components only.
