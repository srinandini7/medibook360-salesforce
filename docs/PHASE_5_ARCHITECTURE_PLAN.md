# MediBook 360 — Phase 5 Architecture Plan

**Status:** Readiness Planning Only — **NO Phase 5 code, Flows, or LWCs implemented or deployed.**  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`, API `68.0`, Option A Schema)

## 1. Existing Automation & Code Baseline (Live Inspection)

- **Existing Custom Apex Classes:** **0** (4 managed `devedapp__*` classes only).
- **Existing Apex Triggers:** **0**.
- **Existing Flows (2):**
  - **`Populate_Patient_DOB_Match_Key`** — Existing flow supporting `Contact.DOB_Match_Key__c` for `Contact.Patient_Mobile_DOB_Matching`. **MUST BE PRESERVED (do not duplicate).**
  - `sfdc_default_ReportExport_Protection_Flow` — Platform default.

## 2. Layered Phase 5 Architecture (Aligned to Option A Objects)

| Layer | Technology | Canonical Objects Used |
| :--- | :--- | :--- |
| Presentation | Lightning Web Components (in `MediBook_360` App) | `Hospital__c`, `Department__c`, `Doctor__c`, `Doctor_Schedule__c`, `Contact`, `Appointment__c`, `Lab_Test__c`, `Lab_Order__c`, `Consultation_Note__c`, `Invoice__c`, `Invoice_Line__c`, `Payment__c` |
| Automation | Salesforce Flows (non-overlapping with Apex) | Reminders, notifications, lightweight status sync |
| Controllers | Thin `@AuraEnabled` Apex Controllers | DTO validation & `AuraHandledException` handling |
| Services | Bulk-safe `with sharing` Apex Services | Scheduling conflict checks, billing/payment totals, lab order pricing |
| Selectors | Centralized `WITH USER_MODE` Selectors | Explicit field lists, bind variables only |
| Validation | Existing 11 Validation Rules + 2 Duplicate Rules | Preserved intact |

## 3. Staged Phase 5 Implementation Sequence

- **Phase 5.1 — Apex Foundation:** Shared `MediBookException`, `SecurityUtil`, Selectors, base tests (`MediBookTestDataFactory`).
- **Phase 5.2 — Appointment Management:** `AppointmentService`, `DoctorScheduleService`, `AppointmentController`, overlap/conflict checks, cancel/reschedule.
- **Phase 5.3 — Consultation & Lab Management:** `LabOrderService`, `ConsultationNoteService`, price snapshot (`Lab_Test__c.Price__c` → `Lab_Order__c.Price_At_Order__c`).
- **Phase 5.4 — Billing & Payments:** `BillingService`, `PaymentService`, invoice line management, multi/partial payments, `Balance_Due__c` & `Status__c` sync.
- **Phase 5.5 — Salesforce Flows:** Notifications, appointment reminders, fault-handled declarative workflows.
- **Phase 5.6 — Lightning Web Components:** Dashboard, booking/calendar UI, doctor/schedule manager, billing/payment workspace inside `MediBook_360`.
