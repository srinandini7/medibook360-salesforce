# MediBook 360 — Phase 11.2.1: Doctor–User Mapping Plan

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Branch / Baseline Commit:** `phase-11-2-security-remediation` / `52048f4`  
**Status:** **PLANNING ONLY — NO RECORDS OR METADATA MODIFIED**

---

## 1. Verified Current State of `Doctor__c.User__c`

Source: `recovery-snapshot/objects/Doctor__c/fields/User__c.field-meta.xml`

| Property | Value |
|---|---|
| Field API Name | `Doctor__c.User__c` |
| Data Type | `Lookup` |
| Reference Target | `User` |
| Relationship Name | `Doctors` |
| Required | `false` |
| Delete Constraint | `SetNull` |
| History Tracking | `false` |
| Live Populated Count | **`0 / 20`** doctors |

---

## 2. Why `Doctor__c.User__c` Is Currently `0 / 20`

1. **Synthetic Data Migration (Phase 4):** All 20 `Doctor__c` records were loaded via Bulk API 2.0 CSV upsert as synthetic hospital catalog data without corresponding Salesforce `User` accounts.
2. **Developer Edition Licence Constraints:** Live org licences verified in Phase 11.2:
   - `Salesforce`: 4 total, 2 used (2 remaining).
   - `Salesforce Platform`: 6 total, 0 used (6 remaining).
   - Even allocating all available licences (8 unused total) could not cover 20 separate named doctors in this Developer Edition org.
3. **Zero-Licence Policy:** Automated testing and remediation phases explicitly prohibit consuming real user licences or creating synthetic production users.
4. **Consequence:** Any future doctor-level sharing rule, `Apex Managed Sharing` routine, or owner-based isolation depends on `Doctor__c.User__c` being populated for the real `User` records that actually log in.

---

## 3. Production Mapping vs. Isolated Test Context

| Context | Strategy | User Licences Consumed | Allowed Now? |
|---|---|---|---|
| **Production (`MediBook360Org`)** | Map `Doctor__c.User__c` **only** when a real staff member is provisioned with a named Salesforce `User` account (no invented identities). | 1 per real active doctor user | **No** (awaiting named users) |
| **Automated Apex Tests (`@IsTest`)** | Create ephemeral `User` records in `@TestSetup` or test methods (`Standard Platform User`, profile `00egK00000FbY2HQAV`), assign `MediBook_Doctor`, and link `Doctor__c.User__c = testUser.Id` inside the rolled-back test transaction. | **0** (rolled back after test) | Yes (in future test phase) |

---

## 4. Preventing Duplicate User-to-Doctor Mappings

Because `Doctor__c.User__c` is a `Lookup` field (Salesforce does not support a native `unique="true"` checkbox on Lookup fields), one `User` could accidentally be linked to two `Doctor__c` records, or a `Doctor__c` could be left unlinked. Recommended enforcement (deferred until Phase 11.2.2+ approval):

1. **Option A — Unique Text Helper + Record-Triggered Flow (Low-Code, Recommended):**
   - Add an internal `User_Id_Key__c` (`Text(18)`, `unique=true`, `externalId=false`, hidden from layouts) populated by a before-save Flow on `Doctor__c` whenever `User__c` is not blank (`User_Id_Key__c = CASESAFEID(User__c)` or 18-char `Id`).
   - Clear `User_Id_Key__c` when `User__c` is blank so multiple unmapped catalog doctors remain allowed.
   - Pros: Enforces 1:1 uniqueness at the database layer (including bulk API/Data Loader), zero Apex maintenance.
2. **Option B — Apex Trigger Validation on `Doctor__c`:**
   - Check in `before insert`/`before update` whether another `Doctor__c` already references the same `User__c`.
   - Pros: No extra field needed; supports rich custom error messages.
   - Cons: Slight race-condition risk under concurrent inserts without locking.

**Recommendation:** Use **Option A** (unique helper field + before-save Flow) when real `User` mappings begin, and enable `<trackHistory>true</trackHistory>` on `Doctor__c.User__c` for auditability of reassignments.

---

## 5. Operational Mapping Checklist (When Named Users Are Approved)

1. Confirm target user's licence type (`Salesforce Platform` or `Salesforce`), active status, and assigned `MediBook_Doctor` Permission Set.
2. Verify `Doctor__c.Medical_Registration_Number__c` matches the clinician's authorized record.
3. Populate `Doctor__c.User__c` (single record or verified CSV update keyed on `Medical_Registration_Number__c`).
4. Verify no duplicate `User__c` references via SOQL:
   ```sql
   SELECT User__c, COUNT(Id) cnt
   FROM Doctor__c
   WHERE User__c != NULL
   GROUP BY User__c
   HAVING COUNT(Id) > 1
   ```
5. Trigger sharing recalculation once Apex managed sharing is approved and deployed.
