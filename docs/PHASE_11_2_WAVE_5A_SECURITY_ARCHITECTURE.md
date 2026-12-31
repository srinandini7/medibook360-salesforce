# MediBook 360 — Phase 11.2 Wave 5A: Receptionist & Billing Security Architecture

**Date:** 2026-12-31  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**API Version:** `68.0`  
**Branch / Commit:** `phase-11-2-security-remediation` / `9f49d56`  
**Status:** **READ-ONLY ARCHITECTURE DESIGN — NO LIVE CHANGES, NO COMMIT**

---

## 1. Verified Baseline

- **OWD (`Private`):** `Appointment__c`, `Consultation_Note__c`, `Invoice__c`, `Contact`, `Payment__c`.
- **OWD (`ControlledByParent`):** `Lab_Order__c` (`Appointment__c`), `Invoice_Line__c` (`Invoice__c`), `Department__c` (`Hospital__c`), `Doctor_Schedule__c` (`Doctor__c`).
- **Wave 1 FLS:** 18/18 `<fieldPermissions>` rows deployed (`76359fe`).
- **Wave 2A–4C:** Identity guardrails (`40c9ab9`), OWD (`61ad0b2`), `SEC-AUD-01/02` (`543955c`), Doctor Managed Sharing (`09ec911`), Batch 100% coverage (`9f49d56`, `42/42` passing, `92%` org-wide coverage).
- **Live Hospitals (`3`):** `HOSP-001` (`MediBook Eastern Hospital`), `HOSP-002` (`MediBook City Hospital`), `HOSP-003` (`MediBook Riverside Hospital`).
- **Live Groups / Assignments:** `0` regular Public Groups, `0` `PermissionSetAssignment`s, `0/20` doctors mapped.

## 2. Critical Schema Findings Driving Wave 5 Design

1. **`Appointment__c`** has optional `Hospital__c` Lookup (populated by `AppointmentBookingFlowAction` when FLS allows).
2. **`Invoice__c`** has `Hospital__c` Lookup.
3. **`Payment__c`** has **NO `Hospital__c` Lookup** (links via `Invoice__c` and `Patient__c`).
4. **`Contact` (Patient)** has **NO `Hospital__c` Lookup** (patients can visit multiple hospitals).
5. **Salesforce Platform Rule:** Criteria-based sharing rules **cannot** filter on Lookup IDs or cross-object formula fields directly; hospital-scoped criteria rules require a **stored text key** (e.g., `Hospital_Code_Key__c` populated by before-save Flow), **OR** Apex Managed Sharing / owner-based Public Groups!

## 3. Target Two-Option Design (Recommended: Option B — Hybrid Hospital-Scoped)

- **Receptionist (`MediBook_Receptionist`):** Hospital-scoped access to `Appointment__c` (`ReadWrite`) + owner/shared `Contact` registration records (`ReadWrite`), **zero** access to `Consultation_Note__c`, `Invoice__c`, `Invoice_Line__c`, `Payment__c`.
- **Billing Staff (`MediBook_Billing_Staff`):** Hospital-scoped access to `Invoice__c` (`ReadWrite`; `Invoice_Line__c` inherits via `ControlledByParent`), `Payment__c` (`ReadWrite`), read-only `Appointment__c` linkage (`Read`), read-only `Contact` + insurance edit (`Read`), **zero** access to `Consultation_Note__c` or `Contact.Allergies__c`.
- **Preserves Wave 4B completely:** Doctor `Assigned_Doctor__c` shares remain untouched and never interact with Receptionist/Billing Public Groups.
