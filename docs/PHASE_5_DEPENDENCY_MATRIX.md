# MediBook 360 — Phase 5 Dependency Matrix

| Phase | Depends On | Blocks | Deliverable |
| :--- | :--- | :--- | :--- |
| **5.1 Apex Foundation** | Phase 3 schema + Phase 4 baseline data | 5.2, 5.3, 5.4 | `MediBookException`, Selectors, `MediBookTestDataFactory` |
| **5.2 Appointment Mgmt** | 5.1 | 5.3, 5.5, 5.6 | `DoctorScheduleService`, `AppointmentService`, `AppointmentController` |
| **5.3 Consultation & Lab** | 5.1, 5.2 | 5.4, 5.5, 5.6 | `LabOrderService`, `ConsultationNoteService` |
| **5.4 Billing & Payments** | 5.1, 5.2, 5.3 | 5.6 | `BillingService`, `PaymentService`, `BillingController` |
| **5.5 Salesforce Flows** | 5.2, 5.3 | 5.6 (optional actions) | Confirmation, reminder, lab-result alert flows + Screen Flow |
| **5.6 Lightning Web Components** | 5.2, 5.3, 5.4 | Final UAT | 6 core LWCs placed in `MediBook_360` App |

## External Prerequisite Check

- Confirm `Lab_Test__c` target count (10 vs 25) **before** UAT demo (does **not** block Phase 5.1–5.4 unit tests, which create isolated `@TestSetup` data).
- Confirm Permission Set FLS grants for the 3 Phase 3 optional External IDs (`Appointment_Code__c`, `Invoice_Number__c`, `Line_Item_Code__c`) if referenced by Apex/LWC.
