# MediBook 360 — Phase 5.2 Rollback Reference

- **Git Baseline Before Phase 5.2:** Commit `8f77156` on branch `phase-3-option-a-deployment`.
- **Safe Non-Destructive Rollback:**
  - `AppointmentTrigger` can be deactivated (`status: Inactive`) without deleting any records or classes.
  - `PinCodeQueueable` is never auto-enqueued (safe by default until a Named Credential is configured).
  - Never use `destructiveChanges.xml` or delete existing `Appointment__c`, `Doctor_Schedule__c`, or `Contact` records.
