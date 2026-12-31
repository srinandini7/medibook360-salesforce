# MediBook 360 — Data Migration Architecture

> **Status:** Design Only. No CSV records have been fabricated or imported into `MediBook360Org`.

## 1. Import Dependency Workflow

```mermaid
flowchart LR
    S1["Step 1: Hospitals (3)"]
    S2["Step 2: Departments (12)"]
    S3["Step 3: Doctors (20)"]
    S4["Step 4: Hospital_Doctor (Optional Junction)"]
    S5["Step 5: Doctor Schedules (80)"]
    S6["Step 6: Lab Tests (25*)"]
    S7["Step 7: Patients (TBD)"]
    S8["Step 8: Operational Data (Appointments / Orders / Invoices / Payments)"]

    S1 --> S2
    S2 --> S3
    S1 --> S4
    S3 --> S4
    S2 --> S4
    S3 --> S5
    S1 --> S5
    S2 --> S5
    S3 --> S8
    S5 --> S8
    S6 --> S8
    S7 --> S8
```

*\*Confirm exact Lab Test count against the full Skillwallet assignment document.*

## 2. Import Sequence & Tool Selection

| Step | Object | Target Count (Skillwallet) | Operation | Tool | Upsert Key | Parent External ID Links |
| :---: | :--- | :---: | :---: | :--- | :--- | :--- |
| 1 | `Hospital__c` | **3** | Upsert | Data Import Wizard or Data Loader | `Hospital_Code__c` | None |
| 2 | `Department__c` | **12** | Upsert | Data Import Wizard or Data Loader | `Department_Code__c` | `Hospital__r.Hospital_Code__c` |
| 3 | `Doctor__c` | **20** | Upsert | Data Import Wizard or Data Loader | `Medical_Registration_Number__c` | `Primary_Department__r.Department_Code__c` *(optional)* |
| 4 | `Hospital_Doctor__c` | As needed | Upsert | Data Loader | `Hospital_Doctor_Code__c` | `Hospital__r.Hospital_Code__c`, `Doctor__r.Medical_Registration_Number__c`, `Department__r.Department_Code__c` |
| 5 | `Doctor_Schedule__c` | **80** | Upsert | **Data Loader** | `Schedule_Code__c` | `Doctor__r.Medical_Registration_Number__c`, `Hospital__r.Hospital_Code__c`, `Department__r.Department_Code__c` |
| 6 | `Lab_Test__c` | **25*** | Upsert | Data Import Wizard or Data Loader | `Test_Code__c` | None |
| 7 | `Patient__c` | TBD | Upsert | Data Import Wizard or Data Loader | `Patient_Code__c` | None |

> **Why Data Loader for `Doctor_Schedule__c`?** Data Loader provides direct multi-parent External ID relationship mapping (`Doctor__r.Medical_Registration_Number__c`, `Hospital__r.Hospital_Code__c`), `.sdl` mapping reuse, batch sizing, and explicit `success`/`error` CSV logs.

## 3. CSV Template Definitions (Headers Only)

1. **`01_hospitals.csv`**
   `Hospital_Code__c,Name,Address__c,City__c,State__c,Postal_Code__c,Phone__c,Email__c,Hospital_Type__c,Bed_Capacity__c,Is_Active__c`
2. **`02_departments.csv`**
   `Department_Code__c,Name,Hospital_Code,Specialty__c,Description__c,Floor_Number__c,Extension_Number__c,Is_Active__c`
3. **`03_doctors.csv`**
   `Medical_Registration_Number__c,Name,First_Name__c,Last_Name__c,Email__c,Phone__c,Specialization__c,Primary_Department_Code,Qualification__c,Years_of_Experience__c,Consultation_Fee__c,Status__c,Is_Active__c`
4. **`04_doctor_schedules.csv`**
   `Schedule_Code__c,Name,Doctor_Medical_Reg_No,Hospital_Code,Department_Code,Schedule_Date__c,Start_Time__c,End_Time__c,Slot_Duration_Minutes__c,Max_Appointments__c,Booked_Count__c,Status__c`
5. **`05_patients.csv`**
   `Patient_Code__c,Name,First_Name__c,Last_Name__c,Date_Of_Birth__c,Gender__c,Email__c,Phone__c,Address__c,Blood_Group__c,Emergency_Contact_Name__c,Emergency_Contact_Phone__c,Allergies__c,Insurance_Provider__c,Insurance_Policy_Number__c`
6. **`06_lab_tests.csv`**
   `Test_Code__c,Name,Category__c,Description__c,Standard_Price__c,Turnaround_Time_Hours__c,Sample_Type__c,Is_Active__c`

*(Optional second pass: if `Department__c.Head_Of_Department__c` is populated, update `Department__c` via Upsert on `Department_Code__c` after Step 3 `Doctor__c` import.)*

## 4. Duplicate Prevention (Matching Rules & Duplicate Rules)

| Object | Matching Rule Criteria | Duplicate Rule Action | Purpose |
| :--- | :--- | :--- | :--- |
| `Hospital__c` | Fuzzy `Name` AND Exact `City__c` | Alert (Block on API/Import option) | Prevents duplicate facilities with different codes. |
| `Doctor__c` | Exact `Medical_Registration_Number__c` OR Exact `Email__c` | **Block** | Enforces unique physician identity. |
| `Patient__c` | Exact `Last_Name__c` AND Exact `Date_Of_Birth__c` AND (Exact `Phone__c` OR Exact `Email__c`) | Alert (Allow with justification on UI; review in import) | Protects against duplicate patient records without blocking legitimate same-name families. |
| `Lab_Test__c` | Fuzzy `Name` AND Exact `Category__c` | Alert | Prevents catalog duplication. |

## 5. Error Handling & Rollback Strategy

- **Batch Size:** Use batch size `50`–`100` for clarity in logs (well within governor limits for 3–80 records).
- **Error Capture:** Save every Data Loader `success*.csv` and `error*.csv` under an untracked local `data/logs/` folder (never commit patient PII to Git).
- **Root-Cause Remediation:** Fix only the failed rows in a delta CSV and re-run **Upsert** (safe because External IDs prevent duplicating already-succeeded rows).
- **Date/Time Format:** Use ISO-8601 (`YYYY-MM-DD` for dates, `HH:mm:ss.000Z` for times/datetimes in Data Loader).

## 6. Re-Import Verification Checklist (For Phase 3/Testing)

- Record counts match expected totals (`3` Hospitals, `12` Departments, `20` Doctors, `80` Schedules, `25*` Lab Tests).
- Re-running Upsert on the identical CSV produces **0 duplicates** and **0 errors**.
- SOQL spot-checks confirm zero null parent lookups on required relationships (`Doctor_Schedule__c.Doctor__c != null`).
- Verify `Department__c.Head_Of_Department__c` circular update pass if used.
