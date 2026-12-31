# MediBook 360 — Phase 11.2 Wave 5A: Test Strategy

**Date:** 2026-12-31  
**Status:** **DESIGN ONLY — NO LIVE CHANGES**

---

| # | Test Scenario | Persona(s) | Expected Outcome |
|---|---|---|---|
| 1 | Receptionist sees own hospital records | H1 Receptionist A & B | B sees A's `HOSP-001` `Appointment__c` |
| 2 | Receptionist blocked from other hospital | H1 Receptionist vs H2 Appt | **0 rows** returned under `WITH USER_MODE` |
| 3 | Receptionist blocked from Consultation Notes | H1 Receptionist | CRUD denied (`ensureReadable` throws) |
| 4 | Billing sees own hospital `Invoice__c` / `Invoice_Line__c` / `Payment__c` | H1 Billing A & B | B sees A's `HOSP-001` billing records |
| 5 | Billing blocked from other hospital financial records | H1 Billing vs H2 Invoice/Payment | **0 rows** returned |
| 6 | Billing blocked from `Consultation_Note__c` & `Contact.Allergies__c` | H1 Billing | CRUD / FLS denied |
| 7 | Wave 4B Doctor isolation unaffected | Doctor A (H1) vs Doctor B (H2) | Still strict 1:1 via `Assigned_Doctor__c` |
| 8 | Hospital Admin retains full authorized access | Admin | `viewAllRecords` retained; `Consultation_Note__c` read-only |
| 9 | Owner access & manual shares preserved | All | Owners & `RowCause = Manual` untouched |
| 10 | Bulk 200 record operations | All | No governor breaches |
| 11 | Wave 1 FLS preserved | All | All 18 `<fieldPermissions>` rows intact |
| 12 | Cross-owner `SEC-AUD-01/02` intact | H1 & H2 Receptionists | Still prevents overlapping bookings & hides booked slots |
