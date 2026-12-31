# MediBook 360 — Phase 11.2 Wave 5A: Deployment Dependencies & Rollback

**Date:** 2026-12-31  
**Status:** **DESIGN ONLY — NO LIVE CHANGES**

---

## 1. Required Wave 5B Metadata (Option 1 — Declarative, Zero Schema Change)

1. **6 Public Groups** (`force-app/main/default/groups/`): `MediBook_H1_Reception`, `MediBook_H2_Reception`, `MediBook_H3_Reception`, `MediBook_H1_Billing`, `MediBook_H2_Billing`, `MediBook_H3_Billing`.
2. **Sharing Rules** (`force-app/main/default/sharingRules/`):
   - `Appointment__c`: H1/H2/H3 Reception (`Edit`), H1/H2/H3 Billing (`Read`).
   - `Invoice__c`: H1/H2/H3 Billing (`Edit`).
   - `Payment__c`: H1/H2/H3 Billing (`Edit`).
   - `Contact`: H1/H2/H3 Reception (`Edit`), H1/H2/H3 Billing (`Read`).
3. **Apex Test Class:** `MediBookWave5SharingTest.cls` (isolated `@IsTest` users added to groups inside `System.runAs(adminUser)`).

*(Zero changes to OWD, FLS, Permission Sets, `MediBookSharingService`, or Wave 2A–4C code.)*

## 2. Deployment Sequence & Rollback

1. Deploy 6 Public Groups → dry-run validate Sharing Rules + test class → deploy.
2. Verify all 42+ existing tests + new Wave 5 tests pass.
3. **Rollback:** Delete the newly added Sharing Rules (restores pure owner-only `Private` access) and remove the 6 empty Public Groups. Zero data loss.

## 3. Real User Provisioning Dependency

- Developer Edition org has **`6` Platform** + **`2` Salesforce** free licences. Live multi-hospital QA across all personas requires assigning real named users into the 6 Public Groups + 4 Permission Sets (deferred until explicit approval).
