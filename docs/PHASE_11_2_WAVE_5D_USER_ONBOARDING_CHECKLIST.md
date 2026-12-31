# MediBook 360 — Phase 11.2 Wave 5D: Administrator User Onboarding Checklist

**Date:** 2026-12-31

---

- [ ] Confirm licence availability (`6` `Salesforce Platform`, `2` `Salesforce` free in `MediBook360Org`).
- [ ] Create real named user accounts (never invent synthetic production staff identities).
- [ ] Place `Doctor`, `Receptionist`, and `Billing` users in **parallel (non-ancestral)** roles so hierarchy upward grants never bypass `Private` OWD.
- [ ] Assign the single appropriate Permission Set (`MediBook_Hospital_Administrator`, `MediBook_Receptionist`, `MediBook_Doctor`, or `MediBook_Billing_Staff`).
- [ ] Add Receptionist/Billing users to exactly one hospital Public Group (`MediBook_H1/H2/H3_Reception` or `MediBook_H1/H2/H3_Billing`).
- [ ] For real doctors only, populate `Doctor__c.User__c` (protected by Wave 2A uniqueness Flow + active-user VR).
- [ ] Run `Database.executeBatch(new MediBookSharingRecalcBatch(), 200)` **only after approval** when onboarding existing appointments.
- [ ] Transfer ownership of hospital-specific records (e.g., `APT-000001`–`APT-000004`) from System Admin to the appropriate hospital-group member if Option 1 sharing is desired for them.
- [ ] Execute `PHASE_11_2_WAVE_5D_UAT_EXECUTION_PLAN.md` and record sign-off evidence.
