# MediBook 360 — Phase 11.2 Wave 2A Deployment Report

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**API Version:** `68.0`  
**Git Branch:** `phase-11-2-security-remediation`  
**Starting Commit:** `6b71fce`  
**Status:** **SUCCEEDED — WAVE 2A DOCTOR IDENTITY GUARDRAILS ONLY**

---

## 1. Components Deployed (4 Approved + 1 Isolated Test Class)

| State | Type | Name | Path |
|---|---|---|---|
| Changed | CustomField | `Doctor__c.User__c` | `force-app/main/default/objects/Doctor__c/fields/User__c.field-meta.xml` (`trackHistory` → `true`) |
| Created | CustomField | `Doctor__c.User_Id_Key__c` | `force-app/main/default/objects/Doctor__c/fields/User_Id_Key__c.field-meta.xml` (`Text(18)`, `unique=true`, `caseSensitive=true`, `externalId=false`) |
| Created | Flow | `Doctor_Before_Save_User_Key` | `force-app/main/default/flows/Doctor_Before_Save_User_Key.flow-meta.xml` (`RecordBeforeSave`, `CreateAndUpdate`, `Active`) |
| Created | ValidationRule | `Doctor__c.Doctor_User_Must_Be_Active` | `force-app/main/default/objects/Doctor__c/validationRules/Doctor_User_Must_Be_Active.validationRule-meta.xml` (`Active`) |
| Created | ApexClass | `DoctorIdentityGuardrailsTest` | `force-app/main/default/classes/DoctorIdentityGuardrailsTest.cls` (+ `-meta.xml`) |

---

## 2. Deployment Evidence

| Stage | Deploy ID | Components | Test Outcome | Elapsed | Status |
|---|---|---|---|---|---|
| **Dry-Run #1** | `0AfgK00000gYyuQSAS` | 5 / 5 validated | 30 / 33 passed (3 test failures — no FLS on `User_Id_Key__c`/`Phone__c` for Admin) | 45.92s | Failed (test-only fix applied; zero FLS changes) |
| **Dry-Run #2** | **`0AfgK00000gZ7GASA0`** | 5 / 5 validated | **33 / 33 passed (100%)** | 54.07s | **Succeeded** |
| **Production Deploy** | **`0AfgK00000gZUpRSAW`** | **5 / 5 deployed** | **33 / 33 passed (100%)** | 40.46s | **Succeeded** |

---

## 3. Out-of-Scope Guardrails Preserved

- OWD settings: **Unchanged**
- Sharing rules & Apex managed sharing: **Unchanged**
- FLS / Permission Sets / Profiles / Roles / Public Groups: **Unchanged**
- Users created / Permission Set assignments: **0**
- Production `Doctor__c.User__c` mappings: **0 / 20** (unchanged)
- GitHub push: **None**
