# MediBook 360 — Salesforce Hospital Appointment, Patient Care & Billing Platform

> **Demonstration Project Notice:** This repository contains synthetic demonstration data and metadata built for a Salesforce Developer Edition environment. Do **not** store real patient health information (PHI) or personally identifiable information (PII) without completing formal security review, named-user provisioning, role-hierarchy alignment, compliance checks, and full User Acceptance Testing (UAT).

---

## 1. Project Overview

**MediBook 360** is an enterprise-grade Salesforce Lightning application managing multi-hospital operations across **3 hospitals**, **12 departments**, **20 doctors**, **80 recurring doctor schedules**, **appointments**, **consultation notes**, **laboratory orders & REST result ingestion**, **invoices**, and **payments** — built with defense-in-depth security (`Private` OWDs, least-privilege Permission Sets, Apex Managed Sharing, and hospital-scoped Public Groups).

## 2. Key Features

- **Appointment Slot Engine & Booking Flow:** `SlotService` + `slotPicker` Lightning Web Component + `MediBook_Appointment_Booking` Screen Flow + `AppointmentBookingFlowAction` invocable facade.
- **Concurrency-Safe Double-Booking Prevention:** `AppointmentTrigger` → `AppointmentBookingService` → `MediBookOccupancyHelper` (`FOR UPDATE` row lock + narrow non-PII `without sharing` / `WITH SYSTEM_MODE` occupancy check).
- **Doctor Identity Guardrails:** `Doctor__c.User__c` history tracking, unique `Doctor__c.User_Id_Key__c` (`Text(18)`), `Doctor_Before_Save_User_Key` before-save Flow, and `Doctor_User_Must_Be_Active` validation rule.
- **Doctor Managed Sharing:** `MediBookSharingService` (`RowCause = Assigned_Doctor__c`), `MediBookSharingRecalcBatch` (`100%` test coverage), `AppointmentTrigger`, `ConsultationNoteTrigger` (with `SetNull` orphan cleanup), and `DoctorTrigger`.
- **Hospital-Scoped Receptionist & Billing Sharing:** 6 Public Groups (`MediBook_H1/H2/H3_Reception`, `MediBook_H1/H2/H3_Billing`) and 18 owner-based sharing rules across `Appointment__c`, `Contact`, `Invoice__c`, and `Payment__c`.
- **Lab Results REST Integration:** `LabResultResource` (`/services/apexrest/lab-results/`) + bulk-safe `LabResultService` (1 SOQL / 1 DML, max 200 items, HTTP 200 / 207 / 400 / 403 / 500).
- **Operational Analytics:** `MediBook Operations` folder, custom report types, reports (`R1`–`R6`, `D1`–`D3`), and dynamic `MediBook Operations Command Centre` dashboard.

## 3. Architecture & Technology Stack

- **Platform:** Salesforce Lightning Experience (`API Version 68.0`)
- **Backend:** Apex (triggers, service layer, selectors, Queueable callout job, REST API, batch recalculation)
- **Frontend:** Lightning Web Components (`slotPicker`)
- **Automation:** Salesforce Flows (`MediBook_Appointment_Booking`, `Doctor_Before_Save_User_Key`)
- **Data Model:** Custom objects (`Hospital__c`, `Department__c`, `Doctor__c`, `Doctor_Schedule__c`, `Appointment__c`, `Consultation_Note__c`, `Lab_Test__c`, `Lab_Order__c`, `Invoice__c`, `Invoice_Line__c`, `Payment__c`) + standard `Contact` (Patient)
- **Testing:** Apex `@IsTest` suite — **44 / 44 passing (100%)**, **92% org-wide coverage**, `MediBookSharingRecalcBatch` **100%**

## 4. Security Model

| Layer | Configuration |
|---|---|
| **OWD (`Private`)** | `Appointment__c`, `Consultation_Note__c`, `Contact`, `Invoice__c`, `Payment__c` |
| **OWD (`ControlledByParent`)** | `Lab_Order__c`, `Invoice_Line__c`, `Department__c`, `Doctor_Schedule__c` |
| **Permission Sets** | `MediBook_Hospital_Administrator`, `MediBook_Receptionist`, `MediBook_Doctor`, `MediBook_Billing_Staff` (least-privilege FLS) |
| **Doctor Sharing** | Apex Managed Sharing (`Assigned_Doctor__c`) via `MediBookSharingService` |
| **Hospital Team Sharing** | 6 Public Groups (`DoesIncludeBosses = false`) + 18 owner-based sharing rules (`0` rules on `Consultation_Note__c`) |

## 5. Installation, Validation & Testing

```bash
# Authenticate to target Salesforce org
sf org login web --alias MediBook360Org

# Dry-run validation against target org
sf project deploy start --dry-run --target-org MediBook360Org --source-dir force-app --test-level RunLocalTests

# Deploy metadata
sf project deploy start --target-org MediBook360Org --source-dir force-app --test-level RunLocalTests

# Run full Apex regression suite with coverage
sf apex run test --target-org MediBook360Org --test-level RunLocalTests --code-coverage --result-format human --wait 15
```

## 6. Known Limitations

- Real named-user UI UAT is pending provisioning of named staff accounts (`0` group members, `0` Permission Set assignments, `0/20` doctors mapped in the reference DE org).
- `Contact` and `Payment__c` do not carry direct `Hospital__c` Lookup fields; under owner-based sharing rules, Admin/integration-owned records do not auto-share to hospital groups.
- Multi-transaction concurrent DML race testing requires parallel external API clients in a sandbox.
- `PinCodeQueueable` requires configuring the `Postal_PIN_API` Named Credential before enabling live PIN lookups.

## 7. Documentation

Full phase-by-phase architecture, reconciliation, security audit, and release reports are indexed in [docs/MEDIBOOK_360_MASTER_DOCUMENTATION_INDEX.md](docs/MEDIBOOK_360_MASTER_DOCUMENTATION_INDEX.md).
