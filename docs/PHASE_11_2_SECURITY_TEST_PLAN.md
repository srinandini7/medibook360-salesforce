# MediBook 360 — Phase 11.2 Security Test Plan

*(To be executed only AFTER approved security changes are deployed.)*
1. Doctor A (`Standard Platform User`) **cannot read or edit** Doctor B's `Appointment__c` or `Consultation_Note__c` under `Private` OWD.
2. Receptionist can create/book/reschedule via `AppointmentBookingFlowAction` and populates `Hospital__c` + `Department__c`.
3. Billing Staff can read/edit `Invoice__c`, `Invoice_Line__c`, `Payment__c` and **cannot** read `Consultation_Note__c`.
4. Hospital Admin retains operational access via `MediBook_Hospital_Administrator`.
5. Prohibited FLS fields (`Appointment_Code__c`, `Transaction_Id__c`, `Allergies__c`) remain hidden/uneditable per persona.
6. `LabResultResource` returns **HTTP 403** for unauthorized user without `Lab_Order__c` edit access.
7. Unauthorized `patientId` / `doctorId` passed to `AppointmentBookingFlowAction` fails safely.
