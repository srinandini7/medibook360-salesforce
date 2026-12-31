# MediBook 360 — Phase 11.1 LWC Integration
- Embedded existing `c:slotPicker` inside `Screen_3_Slot_Picker` of `MediBook_Appointment_Booking`.
- Inputs mapped: `doctorId` ← `{!Pick_Doctor}`, `appointmentType` ← `{!Pick_Appointment_Type}`, `mode` ← `flow`.
- Output mapped: `selectedSlotStart` → `{!varSelectedSlotStart}` (`DateTime`).
- `c:slotPicker` itself required zero modifications.
