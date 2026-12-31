# Practice Defect 01 RCA — `AppointmentBookingService` Row Locking Query

*(Independent historical MediBook 360 dry-run defect — **NOT** a trainer Bug Pack defect.)*

- **Defect ID:** `DEF-P58-01`
- **Environment:** `MediBook360Org` Dry-Run Deploy **`0AfgK00000gPI82SAG`** (Phase 5.2)
- **Symptom:** Deployment compilation failed with `Explicit ORDER BY not allowed when locking rows (Id order is implied) (64:45)`.
- **Expected Behavior:** Lock affected `Doctor__c` rows deterministically before querying overlapping `Appointment__c` records.
- **Actual Behavior:** Adding explicit `ORDER BY Id` alongside `FOR UPDATE` caused SOQL compilation failure across `AppointmentBookingService`, `AppointmentTriggerHandler`, `AppointmentTrigger`, and `AppointmentTriggerHandlerTest`.
- **Reproduction Steps:** Run dry-run deploy with `SELECT Id FROM Doctor__c WHERE Id IN :doctorIds ORDER BY Id FOR UPDATE`.
- **Evidence:** Deploy ID `0AfgK00000gPI82SAG` (4/8 components failed compilation).
- **Order-of-Execution Stage:** Compile-time / Before Trigger (`AppointmentTrigger` → `AppointmentTriggerHandler.beforeInsert/beforeUpdate`).
- **Root Cause:** Salesforce SOQL forbids explicit `ORDER BY` on `FOR UPDATE` queries because locking order by `Id` is automatically enforced internally.
- **Corrective Change:** Removed `ORDER BY Id` while retaining `FOR UPDATE`.
- **Regression Test:** `AppointmentTriggerHandlerTest` (3/3 passing in Run `707gK00001IFXPR`, 200-record bulk verified; `AppointmentBookingService` **92%** coverage).
- **Prevention Strategy:** Always run check-only dry-run validation (`--dry-run`) before production deploy and rely on Salesforce's implied `Id` lock order for `FOR UPDATE`.
