# MediBook 360 — Phase 5.8 Salesforce Order of Execution Analysis

Simplified Salesforce save order (per US-03 requirement):

`System validation → before-save flows → before triggers → custom validation → duplicate rules → save → after triggers → assignment / auto-response / escalation rules → after-save flows → roll-ups & sharing → commit → post-commit emails`

## Defect-Specific Stages Observed

- **`DEF-P58-01` (`AppointmentBookingService`):** Occurred in **Before Trigger** design (`AppointmentTrigger` executes in *before triggers*, after *before-save flows* and before *custom validation rules* such as `Valid_Appointment_Times` and *duplicate rules*). Locking `Doctor__c` in *before triggers* prevents overlapping appointments prior to the **save** step.
- **`DEF-P58-02` (`PinCodeQueueable`):** Occurred at **System Validation / Save** during `Database.update` in async `Queueable` context — Salesforce's State & Country Picklist integrity check rejected `MailingState` without `MailingCountry` before commit.
- **Existing Automation Interaction:** `Populate_Patient_DOB_Match_Key` runs on `Contact` and remains completely unaffected by `PinCodeQueueable` when `Date_of_Birth__c` is unchanged.
