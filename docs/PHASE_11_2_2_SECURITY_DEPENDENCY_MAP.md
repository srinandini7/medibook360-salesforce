# MediBook 360 — Phase 11.2.2: Security Dependency Map

**Date:** 2026-12-30  
**Branch / Baseline Commit:** `phase-11-2-security-remediation` / `76359fe`  
**Status:** **PREPARATION ONLY — NO LIVE CHANGES**

---

## 1. Dependency Chain (Strict Ordering)

```text
Wave 1 — FLS on 6 Pending Fields          [COMPLETE ✅ — Deploy 0AfgK00000gZ7OESA0, 76359fe]
   │
   ▼
Wave 2A — Doctor Identity Guardrails      [NEXT — Proposed, Low Risk]
   • Doctor__c.User__c trackHistory=true
   • Doctor__c.User_Id_Key__c (unique Text 18)
   • Before-save Flow Doctor_Before_Save_User_Key
   • Validation Rule Doctor_User_Must_Be_Active
   │
   ▼
Wave 2B — Real User Provisioning (Manual) [BLOCKED on business input]
   • Confirm named staff accounts + licences (Platform: 6 free, SF: 2 free)
   • Assign MediBook Permission Sets & map real Doctor__c.User__c
   │
   ▼
Wave 3 — OWD Hardening + Sharing Reasons  [REQUIRES EXPLICIT APPROVAL]
   • Set Appointment__c & Consultation_Note__c OWD -> Private
   • Deploy Assigned_Doctor__c sharingReason on both objects
   • (Unlocks Appointment__Share & Consultation_Note__Share in Apex)
   │
   ▼
Wave 4 — Apex Managed Sharing & Batch     [DEPENDS ON WAVE 3]
   • MediBookSharingService.cls
   • MediBookSharingRecalcBatch.cls
   • Extend AppointmentTrigger & Handler (after* events)
   • ConsultationNoteTrigger.trigger, DoctorTrigger.trigger
   • MediBookSharingServiceTest.cls (12 isolation scenarios)
   │
   ▼
Wave 5 — Reception/Billing Sharing Rules  [COORDINATED WITH WAVE 3/4]
   • Peer Role Hierarchy (no Doctor under non-admin roles)
   • Public Groups & minimal Sharing Rules for Receptionist/Billing
   • Run MediBookSharingRecalcBatch + live user-sharing QA
```

---

## 2. Key Risks & Mitigations

| Risk ID | Risk | Impact | Mitigation |
|---|---|---|---|
| **DEP-01** | Deploying `Appointment__Share` Apex before OWD changes from `ReadWrite` | Compile / deployment failure | Strictly gate Wave 4 behind Wave 3 (`Private` OWD). |
| **DEP-02** | Flipping `Appointment__c` OWD to `Private` before Receptionist/Billing sharing or Apex sharing is ready | Temporary lockout of non-admin users | Execute Wave 3, Wave 4, and Wave 5 in a single planned cutover window (currently 0 live transactional records, so cutover risk is low right now!). |
| **DEP-03** | `Doctor__c.User__c` is `0/20` mapped | Real doctor users cannot log in to see assigned appointments | Only map real named accounts; never fabricate production users. |
| **DEP-04** | Developer Edition licence ceiling (`6` Platform + `2` SF available) | Cannot license all 20 synthetic doctors | Use real users only for demo/pilot clinicians; use ephemeral `@IsTest` users for full matrix testing. |
| **DEP-05** | `Doctor_Schedule__c` is `ControlledByParent` via `Doctor__c` | Tightening `Doctor__c` OWD affects schedule edits | Keep `Doctor__c` OWD out of Wave 3 until schedule-edit ownership policy is decided. |
