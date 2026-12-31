# MediBook 360 — Phase 11.1 Apex Validation Report
- **Class:** `AppointmentBookingFlowAction.cls` (`with sharing`, `@InvocableMethod(label='Book MediBook Appointment')`).
- **Server-Side Revalidation:** Checks required IDs, non-past/<=30-day slot window, valid `appointmentType`, `Department__c.Hospital__c == hospitalId`, `Doctor__c.Active__c == true`, and `Doctor__c.Department__c == departmentId`.
- **FLS Compliance:** Inserts via `Database.insert(toInsert, false, AccessLevel.USER_MODE)`. Optional Phase 3 lookups (`Appointment__c.Hospital__c`, `Appointment__c.Department__c`) are populated only when `isCreateable()` is true — zero FLS/OWD bypasses.
- **Concurrency:** Delegates directly to `AppointmentTrigger` → `AppointmentBookingService` (`FOR UPDATE` locking + overlap check).
