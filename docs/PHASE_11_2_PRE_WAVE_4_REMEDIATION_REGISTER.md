# MediBook 360 — Phase 11.2 Pre-Wave 4: Remediation Register

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`

---

## Prioritized Findings & Remediation Plan

| ID | Severity | Area | Description | Evidence | Recommended Solution | Dependencies / Wave 4 Impact |
|---|---|---|---|---|---|---|
| **SEC-AUD-01** | **HIGH** | Apex (`AppointmentBookingService`) | `with sharing` class prevents non-owner conflict visibility under live `Private` OWD | `AppointmentBookingService.cls` L6, L81–89 | Extract lock + conflict query into `private without sharing` inner helper returning boolean only | **Bundle with Wave 4** (prevents double-booking) |
| **SEC-AUD-02** | **HIGH** | Apex (`SlotService`) | `with sharing` + `WITH USER_MODE` hides other users' booked slots under live `Private` OWD | `SlotService.cls` L6, L69–77 | Extract `Start__c`/`End__c` occupancy query into minimal `without sharing` helper (no PII) | **Bundle with Wave 4** (accurate slot picker) |
| **SEC-AUD-03** | **MEDIUM** | Integration (`LabResultService`) | Integration user needs `Appointment__c`/`Lab_Order__c` access under `Private` parent OWD | `LabResultService.cls` L143, `Lab_Order__c` `ControlledByParent` | Provision least-privilege Integration PermSet when enabling live lab integration | Pre-production REST cutover |
| **SEC-AUD-04** | **MEDIUM** | Integration (`PinCodeQueueable`) | Public constructor accepts arbitrary `endpointBase`; no Named Credential configured | `PinCodeQueueable.cls` L17 | Restrict to `callout:` prefix or mark 2-arg constructor `@TestVisible` | Pre-production PIN lookup enablement |
| **SEC-AUD-05** | **MEDIUM** | Master Data (`Doctor__c` OWD) | `Doctor__c` remains `ReadWrite` exposing staff `Phone__c`/`Email__c`/`Medical_Registration_Number__c` and `Doctor_Schedule__c` edits | Live `EntityDefinition` (`ReadWrite`) | Defer until schedule-edit ownership policy is decided; review FLS on clinician PII | Future Wave 5/6 |
| **SEC-AUD-06** | **MEDIUM** | Identity (`Doctor__c.User__c`) | `0 / 20` doctors mapped to real Salesforce Users; `0` PermSet assignments | Live SOQL | Provision named users within DE licence ceiling (`6` Platform, `2` SF free) before live QA | Required for live user-sharing verification |
| **SEC-AUD-07** | **LOW** | Sharing (`Contact` / `Invoice__c`) | Receptionist & Billing sharing rules not yet created | `0` Public Groups, `0` sharing rules | Add peer role hierarchy + minimal Public Group sharing rules | Wave 5 (before onboarding non-admin users) |
| **SEC-AUD-08** | **INFORMATIONAL** | Input Hygiene (`LabResultService`) | String concatenation inside `JSON.deserialize` for `resultTime` | `LabResultService.cls` L222 | Add strict ISO-8601 regex check | Optional polish |

**Summary Counts:** `0` CRITICAL · `2` HIGH · `4` MEDIUM · `1` LOW · `1` INFORMATIONAL.
