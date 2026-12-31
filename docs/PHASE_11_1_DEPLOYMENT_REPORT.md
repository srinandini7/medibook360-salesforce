# MediBook 360 — Phase 11.1 Deployment Report
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`, API `68.0`)
| Stage | Deploy ID | Status | Components | Tests |
| :--- | :--- | :---: | :---: | :---: |
| Dry-Run #1 (`USER_MODE` caught optional FLS) | `0AfgK00000gYgPfSAK` | Failed | 3/3 | 1/3 |
| Dry-Run #2 (FLS-safe `isCreateable()` guard) | **`0AfgK00000gZ0bGSAS`** | **Succeeded** | **3/3** | **3/3** |
| Production Deploy | **`0AfgK00000gZGRVSA4`** | **Succeeded** | **3/3** | **3/3** |
- **Post-Deploy Check:** `Appointment__c` live count = **`0`** (zero artificial production records created).
