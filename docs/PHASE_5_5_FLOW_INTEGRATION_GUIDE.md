# MediBook 360 — Phase 5.5 Flow Integration Guide

1. Open **Setup → Flows → New Flow → Screen Flow**.
2. Create Flow variables: `varDoctorId` (Text, Input), `varAppointmentType` (Text, Input, default `New`), `varSelectedSlotStart` (DateTime, Output).
3. Drag **Appointment Slot Picker (`slotPicker`)** onto a Screen element.
4. Map properties:
   - **Doctor Id** ← `{!varDoctorId}`
   - **Appointment Type** ← `{!varAppointmentType}`
   - **Mode** ← `flow`
   - **Selected Slot Start** → `{!varSelectedSlotStart}` (auto-updated via `FlowAttributeChangeEvent`)
5. **Validation:** Clicking Next without selecting a slot triggers `@api validate()` and blocks continuation with `"Please select an appointment slot before continuing."`.
6. **Next Element:** Pass `{!varDoctorId}`, `{!varSelectedSlotStart}`, and `{!varAppointmentType}` to Create Records (`Appointment__c`) — `AppointmentTrigger` enforces concurrency-safe conflict locking automatically.
7. **Doctor Record Page:** Open Lightning App Builder on `Doctor__c` → drag `slotPicker` → set **Mode** = `readonly`.
