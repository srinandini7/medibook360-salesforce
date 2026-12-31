# MediBook 360 — Phase 3 Batch 0 Baseline

**Date:** 2026-12-29  
**Branch:** `phase-3-option-a-deployment`  
**Org Alias:** `MediBook360Org`  
**Verified Org ID:** `00DgK00000l2sinUAA`  
**Username:** `23x31a6771siiet.3e67e6b4c5d6@agentforce.com`  
**Instance URL:** `https://orgfarm-d23294b7f1-dev-ed.develop.my.salesforce.com`  
**API Version:** `68.0`  
**Global Default `target-org`:** `MediBook360Org`

## Baseline Record Counts (Read-Only SOQL)

| Object API Name | Baseline Count | Notes |
| :--- | :---: | :--- |
| `Hospital__c` | **2** | `HOSP-002`, `HOSP-003` |
| `Department__c` | **4** | `DEPT-001` – `DEPT-004` |
| `Doctor__c` | **5** | `MED-1001` – `MED-1005` |
| `Doctor_Schedule__c` | **10** | Recurring weekly shifts |
| `Appointment__c` | **0** | RecordTypes: `In_person`, `Teleconsultation` |
| `Lab_Test__c` | **10** | Catalog records |
| `Lab_Order__c` | **0** | — |
| `Invoice__c` | **0** | — |
| `Invoice_Line__c` | **0** | — |
| `Consultation_Note__c` | **0** | — |
| `Contact` *(Patient)* | **11** | Canonical Patient model |
| **Total** | **42** | **Verified untouched** |

## Existing Duplicate & Matching Rule Baseline

- **Matching Rule:** `Contact.Patient_Mobile_DOB_Matching` (**Active**)
  - Criteria: `MobilePhone` (Exact, NullNotAllowed) `AND` `DOB_Match_Key__c` (Exact, NullNotAllowed).
- **Duplicate Rule:** `Contact.Patient_Duplicate_Alert` (**Active**)
  - Actions: `Allow` with `Alert` + `Report` on Insert and Update.
  - Security: `EnforceSharingRules`, `sortOrder: 2`.

## Batch 0 Gate Status

- [x] Target Org ID confirmed (`00DgK00000l2sinUAA`)
- [x] Global `target-org` confirmed (`MediBook360Org`)
- [x] Git branch `phase-3-option-a-deployment` created
- [x] Existing metadata retrieved into `recovery-snapshot/`
- [x] Baseline record counts captured (42 total)
- [x] Zero Salesforce records or metadata modified
