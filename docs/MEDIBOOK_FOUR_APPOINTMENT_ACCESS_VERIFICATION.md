# MediBook 360 — Four Appointment Access Verification

**Date:** 2026-12-31  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`

---

## 1. Live `Appointment__Share` Audit (All 4 Records)

| Appointment | Salesforce ID | `UserOrGroupId` | `AccessLevel` | `RowCause` |
|---|---|---|---|---|
| `APT-000001` | `a04gK00000iHcKTQA0` | `005gK0000BvCsuDQQS` *(Admin Owner)* | `All` | `Owner` |
| `APT-000002` | `a04gK00000iHcKUQA0` | `005gK0000BvCsuDQQS` *(Admin Owner)* | `All` | `Owner` |
| `APT-000003` | `a04gK00000iHcKVQA0` | `005gK0000BvCsuDQQS` *(Admin Owner)* | `All` | `Owner` |
| `APT-000004` | `a04gK00000iHcKWQA0` | `005gK0000BvCsuDQQS` *(Admin Owner)* | `All` | `Owner` |

- **Total share rows:** **`4`** (`0` duplicates, `0` unintended shares, `0` `Assigned_Doctor__c` rows — expected because `Doctor__c.User__c` is `0/20`).

## 2. Configuration Verification vs. Effective Named-User Verification

| Persona | Configuration Verified? | Live Named-User Verified? | Reason / Note |
|---|---|---|---|
| **Hospital Admin** | ✅ Yes (`All`/`Owner` on all 4) | ✅ Yes (running Admin) | Full access preserved |
| **Receptionist (H1/H2/H3)** | ✅ Yes (Wave 5B rules + `@IsTest` `MediBookWave5SharingTest`) | ⏳ Pending | `0` `GroupMember`s, `0` `PermissionSetAssignment`s |
| **Billing Staff (H1/H2/H3)** | ✅ Yes (Wave 5B rules + `@IsTest` `MediBookWave5SharingTest`) | ⏳ Pending | `0` `GroupMember`s, `0` `PermissionSetAssignment`s |
| **Doctor** | ✅ Yes (Wave 4B triggers/batch + `@IsTest` `MediBookSharingServiceTest`) | ⏳ Pending | `0 / 20` `Doctor__c.User__c` mappings |

*(Important Option 1 note: Because the 4 appointments are currently owned by System Admin `005gK0000BvCsuDQQS`, owner-based Wave 5B rules will NOT share them to hospital groups until owned by a hospital-group member.)*
