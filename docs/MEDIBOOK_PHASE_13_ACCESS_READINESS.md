# MediBook 360 — Phase 13 User Access Readiness

**Date:** 2026-12-31  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`

---

## Live Licence & User Inventory

| Licence | Total | Used | Available | Status |
|---|---:|---:|---:|---|
| `Salesforce` | `4` | `2` | **`2`** | Active |
| `Salesforce Platform` | `6` | `0` | **`6`** | Active |

- **Active Standard Users (`4`):** 2 System Administrators + 2 Analytics Cloud system users (`0` MediBook staff users).
- **MediBook Public Group Memberships:** **`0`** (6 groups exist with `DoesIncludeBosses=false`).
- **MediBook Permission Set Assignments:** **`0`**.
- **`Doctor__c.User__c` Mappings:** **`0 / 20`**.
- **Readiness Note:** Automated `@IsTest` `System.runAs()` tests can verify every persona cleanly with 0 licences consumed; live UI UAT can accommodate up to **6** Platform staff + **2** full SF users in parallel without purchasing licences.
