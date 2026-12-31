# MediBook 360 — Phase 5.2 Technical Design

- **`SlotService`:** `@AuraEnabled(cacheable=true) getAvailableSlots(Id doctorId, Date targetDate, String appointmentType)` returns `List<SlotOption>` grouped into `Morning` (<12:00), `Afternoon` (12:00–16:59), and `Evening` (>=17:00). Enforces 0–30 day horizon and excludes break windows & blocking appointments (`Booked`, `Checked-in`, `Completed`).
- **`AppointmentBookingService`:** Validates overlap `ExistingStart < NewEnd AND ExistingEnd > NewStart` after acquiring `Doctor__c` `FOR UPDATE` locks (implied Id order). Supports bulk 200-record batches with intra-batch overlap checking.
- **`AppointmentTrigger` + `AppointmentTriggerHandler`:** Thin `before insert, before update` trigger calling `AppointmentBookingService.validateAndPreventConflicts`.
- **`PinCodeQueueable`:** `Queueable, Database.AllowsCallouts` using configurable Named Credential (`callout:Postal_PIN_API` placeholder — no live endpoint configured). Sets `MailingCountry = 'India'` when updating `MailingState` due to enabled State & Country Picklists.
