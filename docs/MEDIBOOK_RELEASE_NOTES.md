# MediBook 360 — Release Notes (Phase 11.2 Security & GitHub Integration)

**Date:** 2026-12-31  
**Release Branch:** `phase-11-2-security-remediation`  
**GitHub:** `https://github.com/srinandini7/medibook360`  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`, API `68.0`)  
**Classification:** **`READY WITH DOCUMENTED GAPS`** *(pending real named-user UI UAT)*

---

## Included Capabilities

- **Wave 1 (`76359fe`):** Least-privilege FLS (18 rows across 4 Permission Sets).
- **Wave 2A (`40c9ab9`):** Doctor identity guardrails (`User__c` history, unique `User_Id_Key__c`, before-save Flow, inactive-user VR).
- **Wave 3 (`61ad0b2`):** `Private` OWD hardening on `Appointment__c`, `Consultation_Note__c`, `Contact`, `Invoice__c` (`Payment__c` preserved `Private`).
- **`SEC-AUD-01/02` (`543955c`):** Minimal `MediBookOccupancyHelper` (`without sharing` + `WITH SYSTEM_MODE`, zero PII) for cross-owner overlap & slot checks.
- **Wave 4B/4C (`09ec911`, `9f49d56`):** Doctor Managed Sharing (`Assigned_Doctor__c`), `MediBookSharingRecalcBatch` (`100%` coverage), 3 triggers.
- **Wave 5B/5C (`a31f2ad`, `18c9b07`):** 6 hospital Public Groups, 18 owner-based Sharing Rules, Billing inheritance & bulk isolation tests.
- **Option B Data:** 4 future `Booked` appointments (`APT-000001`–`APT-000004`) via supported Flow action.
- **Wave 5D (`a79e0f8`):** Final security audit, UAT plan, onboarding checklist & risk register (`44/44` tests pass, `92%` coverage).
