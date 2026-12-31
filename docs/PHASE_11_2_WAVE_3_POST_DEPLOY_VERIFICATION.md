# MediBook 360 — Phase 11.2 Wave 3 Post-Deployment Verification

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Deploy Reference:** `0AfgK00000gZZE1SAO`  
**`SetupAuditTrail` Completion:** `2026-12-30T14:37:02Z` (`owdUpdateFinished`)

---

## 1. Live `EntityDefinition` OWD Verification

| Object | Internal OWD | External OWD | Expected | Status |
|---|---|---|---|---|
| `Appointment__c` | **`Private`** | **`Private`** | `Private` / `Private` | ✅ Verified |
| `Consultation_Note__c` | **`Private`** | **`Private`** | `Private` / `Private` | ✅ Verified |
| `Contact` | **`Private`** | **`Private`** | `Private` / `Private` | ✅ Verified |
| `Invoice__c` | **`Private`** | **`Private`** | `Private` / `Private` | ✅ Verified |
| `Payment__c` | `Private` | `Private` | Preserved `Private` | ✅ Verified |
| `Lab_Order__c` | `ControlledByParent` | `ControlledByParent` | Preserved | ✅ Verified |
| `Invoice_Line__c` | `ControlledByParent` | `ControlledByParent` | Preserved | ✅ Verified |
| `Account` | `ReadWrite` | `Private` | Unchanged | ✅ Verified |
| `Hospital__c` | `ReadWrite` | `Private` | Unchanged | ✅ Verified |
| `Department__c` | `ControlledByParent` | `ControlledByParent` | Unchanged | ✅ Verified |
| `Doctor__c` | `ReadWrite` | `Private` | Unchanged | ✅ Verified |
| `Doctor_Schedule__c` | `ControlledByParent` | `ControlledByParent` | Unchanged | ✅ Verified |
| `Lab_Test__c` | `ReadWrite` | `Private` | Unchanged | ✅ Verified |

*(Also verified via `Organization`: `DefaultContactAccess = None` [`Private`], `DefaultAccountAccess = Edit` [`ReadWrite`].)*

---

## 2. Unchanged Guardrail & Data Counts

| Check | Live Value | Status |
|---|---|---|
| `Doctor__c` total records | **`20`** | ✅ Unchanged |
| `Doctor__c` mapped (`User__c != NULL`) | **`0`** | ✅ Unchanged |
| `Contact` total records | **`11`** | ✅ Unchanged |
| `Appointment__c` total records | **`0`** | ✅ Unchanged |
| `PermissionSetAssignment` (4 MediBook PermSets) | **`0`** | ✅ Unchanged |
| Wave 2A (`Doctor_Before_Save_User_Key`, `Doctor_User_Must_Be_Active`, `User_Id_Key__c`, `User__c` history) | Intact & passing tests | ✅ Verified |

---

## 3. Remaining Limitations

- **Wave 4 Not Started:** `Appointment__Share` and `Consultation_Note__Share` are now unlocked at the platform level, but **no Apex managed sharing triggers, classes, batches, or sharing reasons** were created in Wave 3.
- **No Receptionist/Billing Sharing Rules Yet:** Until Wave 4/5 sharing rules are approved, non-admin users only see records they own (or admins with `viewAllRecords`).
- **Doctor Mapping Still `0 / 20`:** Real named staff accounts have not been provisioned.
