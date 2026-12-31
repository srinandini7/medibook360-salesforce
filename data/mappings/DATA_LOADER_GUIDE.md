# MediBook 360 — Salesforce Data Loader Step-by-Step Guide

Use this guide when importing via the **Salesforce Data Loader GUI** using the mapping CSVs in `data/mappings/`.

1. **Login:** Launch Data Loader → OAuth Login → select **Production** → authenticate to `MediBook360Org` (`00DgK00000l2sinUAA`).
2. **Select Operation:** Click **Upsert**.
3. **Select Target Object:** Choose the object in dependency order:
   1. `Hospital__c`
   2. `Department__c`
   3. `Doctor__c`
   4. `Doctor_Schedule__c`
   5. `Lab_Test__c` *(when confirmed)*
4. **Select External ID Field:**
   - `Hospital__c` → `Hospital_Code__c`
   - `Department__c` → `Department_Code__c`
   - `Doctor__c` → `Medical_Registration_Number__c`
   - `Doctor_Schedule__c` → `Schedule_External_ID__c`
   - `Lab_Test__c` → `Test_Code__c`
5. **Load CSV:** Select the corresponding CSV from `data/import/`.
6. **Map Parent Relationships (Step 2b):**
   - `Department__c`: `Hospital__c` → match via `Hospital_Code__c` (`Hospital__r:Hospital_Code__c`)
   - `Doctor__c`: `Department__c` → match via `Department_Code__c` (`Department__r:Department_Code__c`)
   - `Doctor_Schedule__c`: `Doctor__c` → match via **`Medical_Registration_Number__c`** (`Doctor__r:Medical_Registration_Number__c`)
7. **Map Columns:** Auto-match or manually align columns using `data/mappings/*_mapping.csv`.
8. **Run Import:** Click **Next → Finish** and save `success*.csv` and `error*.csv` to `data/logs/`.
9. **Inspect Logs:** Confirm `0` error rows and re-check record counts in Salesforce.
