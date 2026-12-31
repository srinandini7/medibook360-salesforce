# MediBook 360 — Phase 5.2 Deployment Report

**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`, API `68.0`)

| Stage | Deploy ID | Status | Components | Tests |
| :--- | :--- | :---: | :---: | :---: |
| Dry-Run #1 (caught `ORDER BY Id` w/ `FOR UPDATE`) | `0AfgK00000gPI82SAG` | Failed | 4/8 | 0 |
| Dry-Run #2 (caught State/Country picklist) | `0AfgK00000gPUHFSA4` | Failed | 8/8 | 9/10 |
| Dry-Run #3 (final) | **`0AfgK00000gP8yJSAS`** | **Succeeded** | **8/8** | **10/10** |
| Production Deploy | **`0AfgK00000gPUsLSAW`** | **Succeeded** | **8/8** | **10/10** |

## Post-Deployment Record Counts

`Hospital__c`: **3**, `Department__c`: **12**, `Doctor__c`: **20**, `Doctor_Schedule__c`: **80**, `Lab_Test__c`: **10** *(held)*, `Contact`: **11**, `Appointment__c`: **0**.
