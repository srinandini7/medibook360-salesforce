# MediBook 360 — Phase 11.1 Manual Verification Checklist
*(Pending manual execution in Lightning Experience — NOT claimed passed.)*
- [ ] Run `MediBook Appointment Booking` Flow from Setup → Flows → Run
- [ ] Step 1: Select Hospital & Step 1b: verify filtered Departments
- [ ] Step 2: Select active Doctor & Appointment Type
- [ ] Step 3: Verify `slotPicker` loads live slots, filters Morning/Afternoon/Evening, blocks Next without selection
- [ ] Step 4: Select existing `Contact` patient & enter optional reason
- [ ] Step 5: Review details & confirm booking
- [ ] Verify saved `Appointment__c` record & lifecycle statuses (`Booked`, `Checked-in`, `Completed`, `Cancelled`, `No-show`)
- [ ] Capture genuine UI screenshots
