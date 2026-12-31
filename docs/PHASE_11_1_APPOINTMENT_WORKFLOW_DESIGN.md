# MediBook 360 — Phase 11.1 Appointment Workflow Design
```mermaid
flowchart LR
    S1["Screen 1: Hospital"] --> S1B["Screen 1b: Department (filtered)"]
    S1B --> S2["Screen 2: Doctor + Type"]
    S2 --> S3["Screen 3: c:slotPicker LWC"]
    S3 --> S4["Screen 4: Patient (Contact) + Reason"]
    S4 --> S5["Screen 5: Review & Confirm"]
    S5 --> ACT["AppointmentBookingFlowAction (@InvocableMethod)"]
    ACT --> TRG["AppointmentTrigger -> AppointmentBookingService (FOR UPDATE)"]
```
- Reuses existing `slotPicker`, `SlotService`, `AppointmentTrigger`, `AppointmentTriggerHandler`, and `AppointmentBookingService` (zero parallel booking engine).
