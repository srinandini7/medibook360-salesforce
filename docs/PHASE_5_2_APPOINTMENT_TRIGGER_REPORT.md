# MediBook 360 — Phase 5.2 Appointment Trigger Report

- **Trigger:** `force-app/main/default/triggers/AppointmentTrigger.trigger` (`before insert, before update`)
- **Handler:** `force-app/main/default/classes/AppointmentTriggerHandler.cls`
- **Service:** `force-app/main/default/classes/AppointmentBookingService.cls`
- **Test Coverage:** `AppointmentTrigger` (**100%**), `AppointmentTriggerHandler` (**100%**), `AppointmentBookingService` (**92%**).
- **Bulk Verified:** 200-record insert & update test passed in `AppointmentTriggerHandlerTest.testBulk200Appointments`.
- **Conflict Scenarios Verified:** Exact duplicate, partial overlap, contained, containing, different doctor allowed, `Cancelled` allowed, `No-show` allowed, unrelated update allowed, reschedule conflict blocked, simulated `UNABLE_TO_LOCK_ROW` error surfaced cleanly.
