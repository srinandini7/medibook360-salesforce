# MediBook 360 — Phase 11.2 Wave 3 Deployment Report

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**API Version:** `68.0`  
**Git Branch:** `phase-11-2-security-remediation`  
**Starting Commit:** `40c9ab9`  
**Status:** **SUCCEEDED — WAVE 3 OWD HARDENING COMPLETE**

---

## 1. Deployment Summary

| Stage | Deploy ID | Components | Changed | Unchanged | Tests | Elapsed | Status |
|---|---|---|---|---|---|---|---|
| **Dry-Run Validation** | **`0AfgK00000gZQKQSA4`** | 18 / 18 | 4 `CustomObject` | 14 child fields/VRs | 33 / 33 passed | 35.01s | **Succeeded** |
| **Production Deploy** | **`0AfgK00000gZZE1SAO`** | 18 / 18 | 4 `CustomObject` | 14 child fields/VRs | 33 / 33 passed | 46.42s | **Succeeded** |

---

## 2. Exact Metadata Files Modified (4 Object Metadata Files Only)

1. `force-app/main/default/objects/Appointment__c/Appointment__c.object-meta.xml` (`sharingModel`: `ReadWrite` → `Private`)
2. `force-app/main/default/objects/Consultation_Note__c/Consultation_Note__c.object-meta.xml` (`sharingModel`: `ReadWrite` → `Private`)
3. `force-app/main/default/objects/Invoice__c/Invoice__c.object-meta.xml` (`sharingModel`: `ReadWrite` → `Private`)
4. `force-app/main/default/objects/Contact/Contact.object-meta.xml` (`sharingModel` & `externalSharingModel`: `ControlledByParent` → `Private`)

*(Zero changes to `Account`, `Payment__c`, `Hospital__c`, `Department__c`, `Doctor__c`, `Doctor_Schedule__c`, `Lab_Test__c`, `Lab_Order__c`, `Invoice_Line__c`, FLS, Permission Sets, Profiles, Roles, Groups, Sharing Rules, Apex, Flows, LWCs, or records.)*

---

## 3. Asynchronous OWD Finalization (`SetupAuditTrail`)

Salesforce finalized the Organization-Wide Defaults recalculation asynchronously ~40s after deploy completion:
- `14:36:29Z`: Started OWD updates (`Invoice__c`, `Appointment__c`, `Consultation_Note__c`, `Contact`).
- `14:36:46Z`: `Invoice__c` internal → **`Private`**.
- `14:36:50Z`: `Appointment__c` internal → **`Private`**.
- `14:36:54Z`: `Consultation_Note__c` internal → **`Private`**.
- `14:37:02Z`: `Contact` internal & external → **`Private`**.
- `14:37:02Z`: **`owdUpdateFinished` — Finished Organization-Wide Defaults update.**
