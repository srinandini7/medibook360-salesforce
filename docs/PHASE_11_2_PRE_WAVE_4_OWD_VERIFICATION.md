# MediBook 360 — Phase 11.2 Pre-Wave 4: Live OWD Verification

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Source:** Live SOQL against `EntityDefinition` and `Organization`

---

## 1. Live OWD Inventory (All 13 Objects Verified)

| Object | Internal OWD (`EntityDefinition`) | External OWD (`EntityDefinition`) | Expected / Baseline | Status |
|---|---|---|---|---|
| `Appointment__c` | **`Private`** | **`Private`** | `Private` | ✅ Verified |
| `Consultation_Note__c` | **`Private`** | **`Private`** | `Private` | ✅ Verified |
| `Invoice__c` | **`Private`** | **`Private`** | `Private` | ✅ Verified |
| `Contact` | **`Private`** | **`Private`** | `Private` | ✅ Verified |
| `Account` | `ReadWrite` | `Private` | `ReadWrite` (unchanged) | ✅ Verified |
| `Payment__c` | `Private` | `Private` | `Private` | ✅ Verified |
| `Lab_Order__c` | `ControlledByParent` | `ControlledByParent` | Inherits `Appointment__c` (`Private`) | ✅ Verified |
| `Invoice_Line__c` | `ControlledByParent` | `ControlledByParent` | Inherits `Invoice__c` (`Private`) | ✅ Verified |
| `Hospital__c` | `ReadWrite` | `Private` | Unchanged master catalog | ✅ Verified |
| `Department__c` | `ControlledByParent` | `ControlledByParent` | Inherits `Hospital__c` | ✅ Verified |
| `Doctor__c` | `ReadWrite` | `Private` | Unchanged (see `SEC-AUD-05`) | ✅ Verified |
| `Doctor_Schedule__c` | `ControlledByParent` | `ControlledByParent` | Inherits `Doctor__c` | ✅ Verified |
| `Lab_Test__c` | `ReadWrite` | `Private` | Unchanged master catalog | ✅ Verified |

**Cross-check (`Organization` object):**
- `DefaultAccountAccess = Edit` (`ReadWrite`)
- `DefaultContactAccess = None` (`Private`)

---

## 2. Share Objects Unlocked by Wave 3

Live `EntityDefinition` query confirmed both custom share objects now exist:
- **`Appointment__Share`** — ✅ Present
- **`Consultation_Note__Share`** — ✅ Present

*(Both are prerequisites for Wave 4 Apex Managed Sharing.)*
