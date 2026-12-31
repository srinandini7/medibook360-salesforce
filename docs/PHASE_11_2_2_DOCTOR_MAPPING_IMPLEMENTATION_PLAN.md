# MediBook 360 — Phase 11.2.2: Doctor Identity Mapping Implementation Plan

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Branch / Baseline Commit:** `phase-11-2-security-remediation` / `76359fe`  
**Status:** **DESIGN & PREPARATION ONLY — NO LIVE CHANGES**

---

## 1. Verified Current State of `Doctor__c.User__c`

Source: `recovery-snapshot/objects/Doctor__c/fields/User__c.field-meta.xml` + live SOQL on `MediBook360Org`.

| Property | Verified Value |
|---|---|
| Exists | **Yes** |
| Field API Name | `Doctor__c.User__c` |
| Relationship Type | `Lookup` (not Master-Detail) |
| Target Object | `User` (`relationshipName = Doctors`) |
| Required | `false` |
| Unique Constraint | **None** (native `unique` is unavailable on Salesforce Lookup fields) |
| Delete Constraint | `SetNull` |
| History Tracking | `false` |
| Total `Doctor__c` Records | **20** |
| Mapped `Doctor__c` (`User__c != NULL`) | **0 / 20** |
| Apex References | `MediBookSelectors.cls` (L25 SELECT), `MediBookSharingSecurityTest.cls` (L17 test setup) |
| Flow References | **0** |
| Validation Rule References | **0** |

**Why 0 / 20 are mapped:** All 20 `Doctor__c` records are **synthetic catalog records** imported during Phase 4 without corresponding named Salesforce `User` accounts. Developer Edition org licences (`Salesforce`: 2 free; `Salesforce Platform`: 6 free) cannot accommodate 20 separate clinician logins. No users were invented or auto-assigned.

---

## 2. Target Identity Mapping Model

| Rule | Specification |
|---|---|
| **One active User per Doctor** | A `Doctor__c` record holds a single `User__c` lookup pointing to an active Salesforce `User`. |
| **One active Doctor per User** | Enforce **1:1 uniqueness** unless a documented business exception is formally approved. |
| **Duplicate mapping prevention** | Add minimal internal helper field `Doctor__c.User_Id_Key__c` (`Text(18)`, `unique=true`, `externalId=false`, hidden from layouts) populated via a before-save Flow on `Doctor__c`: set to `CASESAFEID(User__c)` when `User__c != NULL`; cleared to `NULL` when `User__c == NULL`. Guarantees database-level uniqueness across UI, Apex, and Bulk API 2.0 while allowing multiple unmapped doctors. |
| **Inactive users** | Validation rule / before-save check prevents mapping a `Doctor__c` to an inactive `User` (`User.IsActive == false`). When an already-mapped user is deactivated, sharing automatically stops granting login access and a reconciliation job removes obsolete shares. |
| **Departed doctors** | Set `Doctor__c.Active__c = false`, clear `Doctor__c.User__c = NULL` (which clears `User_Id_Key__c`), and trigger sharing recalculation to revoke active clinical shares while retaining historical `Appointment__c` / `Consultation_Note__c` records for audit. |
| **Unmapped doctors** | Allowed in catalog (`User__c = NULL`, `User_Id_Key__c = NULL`). Booking continues to succeed; sharing service skips null `User__c` without blocking transactions and logs/flags unmapped assignments for admin review. |
| **Users changing hospitals** | Update `Doctor__c.Department__c` (and reassign future `Doctor_Schedule__c` records). If cross-hospital isolation is introduced later, run the sharing recalculation batch to align historical vs. active access. |
| **Audit history** | Enable `<trackHistory>true</trackHistory>` on `Doctor__c.User__c` so every mapping assignment, change, or clearing is recorded in `Doctor__History`. |

**Alternative evaluated (rejected):** Apex-only uniqueness validation (`before insert`/`before update` on `Doctor__c`). Rejected as the primary guard because concurrent Bulk API updates can race without locking, whereas `unique=true` on `User_Id_Key__c` is atomically enforced by Salesforce.

---

## 3. Minimal Additive Schema Changes (Proposed — Not Deployed)

| Object | Change | Purpose |
|---|---|---|
| `Doctor__c.User__c` | Update `<trackHistory>true</trackHistory>` | Audit history for identity changes |
| `Doctor__c.User_Id_Key__c` *(new)* | `Text(18)`, `unique=true`, `caseSensitive=true`, hidden from layouts | Enforces 1:1 User-to-Doctor uniqueness |
| `Doctor__Before_Save_User_Key` *(new Flow)* | Before-save record-triggered Flow on `Doctor__c` | Sets `User_Id_Key__c = CASESAFEID(User__c)` or `NULL` |
| `Doctor_User_Must_Be_Active` *(new VR)* | `AND(NOT(ISBLANK(User__c)), NOT(User__r.IsActive))` | Blocks mapping to inactive users |

*(Zero changes to existing `Medical_Registration_Number__c`, `Active__c`, or `Doctor__c` records.)*
