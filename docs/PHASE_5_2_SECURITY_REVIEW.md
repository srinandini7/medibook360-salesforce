# MediBook 360 — Phase 5.2 Security Review

- All new classes declare `with sharing`.
- `SlotService` and `PinCodeQueueable` use `WITH USER_MODE` / `AccessLevel.USER_MODE`.
- `AppointmentBookingService` queries existing `Appointment__c` conflicts in system context *after* `FOR UPDATE` lock acquisition so a user cannot double-book another user's private appointment slot; zero patient PII is exposed in error messages.
- `SlotService` returns only slot times, period, and `doctorId` (zero patient fields).
- Zero secrets or hardcoded production endpoints.
- Pending FLS approvals (`Appointment_Code__c`, `Invoice_Number__c`, `Line_Item_Code__c`) remain **unmodified**.
