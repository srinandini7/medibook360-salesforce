# MediBook 360 — Phase 5 LWC Design

**Status:** Planning Only — Not Created.  
**Target Container:** Existing `MediBook_360` Lightning Experience Application.

## Proposed Core Components (Phase 5.6)

| Component Name | Target Placement | Primary Apex Controller | Role-Appropriate UX |
| :--- | :--- | :--- | :--- |
| `medibookDashboard` | `MediBook_360` Home | `AppointmentController` / `BillingController` | KPI cards scoped by user's readable objects (gracefully hides billing/clinical tiles if user lacks FLS). |
| `doctorScheduleBoard` | App Tab / `Doctor__c` Page | `AppointmentController` | Displays weekly `Day_of_Week__c`, `Start_Time__c`–`End_Time__c`, break window, and open slots across 20 doctors / 80 schedules. |
| `appointmentBookingModal` | Quick Action / `Contact` Page | `AppointmentController` | Patient (`Contact`) → Hospital/Dept → Doctor → DateTime slot picker with real-time conflict check. |
| `appointmentManager` | App Tab | `AppointmentController` | Filterable list/calendar for reschedule, check-in, cancel, and status updates. |
| `labOrderPanel` | `Appointment__c` Record Page | `LabOrderService` wrapper | Order `Lab_Test__c` items, track status, enter results (Doctor FLS). |
| `billingWorkspace` | `Invoice__c` / `Contact` Record Page | `BillingController` | Manage `Invoice_Line__c`, waivers, view `Net_Payable__c` / `Balance_Due__c`, and record multiple/partial `Payment__c` transactions. |

## UX & Security Standards

- `@wire` with `cacheable=true` for reads; `refreshApex()` after imperative writes.
- Disable submit buttons while saving to prevent duplicate bookings/payments.
- Scoped `lightning-spinner` and normalized `ShowToastEvent` error messages.
- **No UI-only security** — server-side `WITH USER_MODE` / FLS always governs visibility.
- Zero hardcoded IDs; zero real patient data.
