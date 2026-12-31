# MediBook 360 — Skillwallet Demo Script
1. **Hospital Setup (2 min):** Open `MediBook_360` app → show 3 Hospitals, 12 Departments, 20 Doctors, 80 Schedules linked via `Medical_Registration_Number__c`.
2. **Slot Picker LWC (3 min):** Add `slotPicker` to a Screen Flow (pass `Doctor__c` Id + `New`) → toggle Morning/Afternoon/Evening → test 30-day nav → click Next without selection to trigger `validate()` → open `Doctor__c` Record Page (`mode="readonly"`).
3. **Appointment Engine (2 min):** Show `SlotService`, `AppointmentTrigger`, `AppointmentBookingService` (`FOR UPDATE` locking + overlap rule) and `AppointmentTriggerHandlerTest` results.
4. **PIN-Code Queueable (1 min):** Show `PinCodeQueueable` + `PinCodeQueueableTest` (`HttpCalloutMock`). Note `Postal_PIN_API` Named Credential pending.
5. **Lab Results REST API (3 min):** Walk through `POST /services/apexrest/lab-results/` in Workbench REST Explorer using `PHASE_5_3_REST_API_DESIGN.md` examples (`200`/`207`/`400`) + show 1 SOQL/1 DML 200-record proof.
6. **Reports (2 min):** Open `MediBook Operations` folder → show 3 Custom Report Types + R1–R6 (noting UI formula polish & pending Billing Officer subscription).
7. **Dashboard (2 min):** Open `MediBook Operations Command Centre` (`LoggedInUser`, 7 components, Hospital filter, `<8%` No-Show Gauge).
8. **Testing & RCA (2 min):** Show Run `707gK00001IFiCs` (26/26 pass, 92% coverage) + `DEF-P58-01` & `DEF-P58-02` RCAs (noting trainer Bug Pack pending).
