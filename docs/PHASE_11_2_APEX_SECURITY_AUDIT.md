# MediBook 360 — Phase 11.2 Apex Security Audit

- All 9 production classes declare **`with sharing`**.
- `SlotService`, `MediBookSelectors`, `PinCodeQueueable`, `LabResultService`, and `AppointmentBookingFlowAction` enforce **`WITH USER_MODE`** / **`AccessLevel.USER_MODE`**.
- `AppointmentBookingService` queries conflicts in system context *after* `FOR UPDATE` locking intentionally so a user cannot double-book another user's private appointment slot; zero patient PII is returned in `addError()` messages.
- `LabResultResource` verifies CRUD/FLS up front and returns **HTTP 403** if unauthorized.
- **Finding (`APEX-01`, Medium):** `AppointmentBookingFlowAction` validates `Department__c.Hospital__c` and `Doctor__c.Department__c`, and once `Appointment__c` OWD is `Private`, should rely on `WITH USER_MODE` for `Contact` authorization so a user cannot book for an inaccessible patient.
