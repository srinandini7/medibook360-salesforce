# MediBook 360 — Phase 5 Flow Design

**Status:** Planning Only — Not Created.

## Existing Flows to Preserve (Do Not Duplicate)

1. **`Populate_Patient_DOB_Match_Key`** — Already active/present in `MediBook360Org`. Leave untouched.
2. **`sfdc_default_ReportExport_Protection_Flow`** — Platform default. Leave untouched.

## Proposed Additive Flows (Phase 5.5)

| Flow API Name | Type | Object / Trigger | Purpose | Overlap Check |
| :--- | :--- | :--- | :--- | :--- |
| `MB_Appointment_Confirmation_RTF` | Record-Triggered (After Save) | `Appointment__c` Create (`Status__c = Scheduled/Confirmed`) | Send confirmation email / custom notification to patient & assigned doctor (`Doctor__c.User__c`). | Notifications only; no counter updates. |
| `MB_Appointment_Reminder_SCH` | Scheduled-Triggered | `Appointment__c` (`Start__c` within 24h) | Send reminder notification for upcoming confirmed visits. | Read-only reminder. |
| `MB_Lab_Result_Alert_RTF` | Record-Triggered (After Save) | `Lab_Order__c` Update (`Status__c = Completed`) | Alert ordering doctor (`Ordered_By__r.User__c` or `Appointment__r.Doctor__r.User__c`). | Notification only. |
| `MB_Book_Appointment_SF` | Screen Flow | Lightning Quick Action / Home | Declarative guided booking calling `AppointmentService` Apex Invocable action. | Reuses single Apex logic source. |

## Fault Handling Standard

Every Flow element performing DML or Email/Notification actions must wire a **Fault Connector** to a user-safe error screen (Screen Flow) or safe error logging path without exposing stack traces or patient PII.
