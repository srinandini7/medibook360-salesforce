# MediBook 360 — Phase 11.1 Flow Implementation
- **Flow API Name:** `MediBook_Appointment_Booking` | **Label:** `MediBook Appointment Booking` | **Status:** **`Active`** | **API:** `68.0`
- **Screens:** Step 1 Hospital → Step 1b Department (filtered by `Hospital__c`) → Step 2 Doctor (`Active__c = true`, filtered by `Department__c`) + Appointment Type → Step 3 `c:slotPicker` LWC → Step 4 Patient (`Contact`) + optional Reason → Step 5 Review & Confirm → `AppointmentBookingFlowAction` → Confirmation / Error screen.
- **Fault Handling:** Wired `<faultConnector>` + decision on `varBookingSuccess` to friendly error screen.
