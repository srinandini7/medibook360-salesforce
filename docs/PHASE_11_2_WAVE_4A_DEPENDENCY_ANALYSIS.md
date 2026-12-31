# MediBook 360 — Phase 11.2 Wave 4A: Dependency Analysis & Deployment Sequence

**Date:** 2026-12-30  
**Status:** **DESIGN ONLY — NO LIVE CHANGES**

---

## 1. Prerequisites Already Satisfied ✅

- Wave 1 FLS on 6 pending fields deployed (`76359fe`).
- Wave 2A doctor identity guardrails deployed (`40c9ab9`).
- Wave 3 OWD hardening deployed (`61ad0b2`): `Appointment__c`, `Consultation_Note__c`, `Contact`, `Invoice__c`, `Payment__c` = `Private`.
- `Appointment__Share` & `Consultation_Note__Share` live in `EntityDefinition`.
- `SEC-AUD-01` & `SEC-AUD-02` remediated via `MediBookOccupancyHelper` (`543955c`, `35/35` passing, `92%` coverage).

## 2. Remaining Production Prerequisites (Before Real User Acceptance)

1. Provision named staff Salesforce `User` accounts (DE ceiling: `6` Platform + `2` SF free).
2. Assign `MediBook_Doctor`, `MediBook_Receptionist`, `MediBook_Billing_Staff`, `MediBook_Hospital_Administrator` Permission Sets.
3. Map real clinician accounts to `Doctor__c.User__c` (currently `0 / 20`).
4. Approve **Wave 5** peer role hierarchy + minimal Public Group sharing rules for Receptionist (`Appointment__c`, `Contact`) and Billing (`Appointment__c`, `Contact`, `Invoice__c`, `Payment__c`).

## 3. Recommended Wave 4B Deployment Sequence

1. **Sharing Reasons metadata:** `Appointment__c.Assigned_Doctor__c` + `Consultation_Note__c.Assigned_Doctor__c`.
2. **Core Apex classes:** `MediBookSharingService.cls` + `MediBookSharingRecalcBatch.cls`.
3. **Triggers & handler:** Extend `AppointmentTrigger` / `AppointmentTriggerHandler` (`after*`); deploy `ConsultationNoteTrigger.trigger` and `DoctorTrigger.trigger`.
4. **Tests & validation:** Deploy `MediBookSharingServiceTest.cls`; run dry-run with `RunLocalTests` (`≥49` tests expected, `≥85%` coverage).
5. **Production deploy + verify:** Deploy validated Wave 4B package; verify sharing reasons, triggers, and full regression suite; keep `Doctor__c.User__c` at `0/20` until real named users are approved.
