# MediBook 360 — Phase 11.2 Security Baseline (Live Audit)

**Date:** 2026-12-30 | **Org:** `MediBook360Org` (`00DgK00000l2sinUAA`, API `68.0`) | **Mode:** Read-Only Planning

## Live OWD (All 12 Objects)

| Object | Internal OWD | External OWD | Risk |
| :--- | :--- | :--- | :---: |
| `Appointment__c` | `ReadWrite` | `Private` | **HIGH** |
| `Consultation_Note__c` | `ReadWrite` | `Private` | **HIGH** |
| `Contact` *(Patient)* | `ReadWrite` | `Private` | **HIGH** |
| `Invoice__c` | `ReadWrite` | `Private` | **HIGH** |
| `Lab_Order__c` | `ControlledByParent` *(via `Appointment__c`)* | `ControlledByParent` | **HIGH (inherits)** |
| `Invoice_Line__c` | `ControlledByParent` *(via `Invoice__c`)* | `ControlledByParent` | **HIGH (inherits)** |
| `Hospital__c` | `ReadWrite` | `Private` | MEDIUM |
| `Department__c` | `ControlledByParent` *(via `Hospital__c`)* | `ControlledByParent` | MEDIUM |
| `Doctor__c` | `ReadWrite` | `Private` | MEDIUM |
| `Doctor_Schedule__c` | `ControlledByParent` *(via `Doctor__c`)* | `ControlledByParent` | MEDIUM |
| `Lab_Test__c` | `ReadWrite` | `Private` | LOW |
| `Payment__c` | **`Private`** | **`Private`** | **LOW (Compliant)** |

- **Mapped Doctors (`Doctor__c.User__c != null`):** **`0 / 20`**.
- **MediBook Permission Set Assignments:** **`0`**.
- **MediBook User Roles:** **`0`** (only default sample roles `CEO`, `CFO`, `COO`, Sales/Support).
- **Pending FLS Grants (`FieldPermissions` rows in `MediBook_*`):** **`0`**.
