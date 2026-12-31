# MediBook 360 — Revised External ID Strategy (Option A)

> Reuses all **7 existing External IDs** already deployed in `MediBook360Org`. Zero duplicate External ID fields are created on objects that already have one.

## 1. External ID Reconciliation Table

| Object | Existing External ID Field | Status | Type / Length | Existing Format Sample | Action |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `Hospital__c` | `Hospital_Code__c` | **Live** | Text(20), Req, Uniq, ExtID | `HOSP-002`, `HOSP-003` | **REUSE** |
| `Department__c` | `Department_Code__c` | **Live** | Text(30), Uniq, ExtID | `DEPT-001` – `DEPT-004` | **REUSE** |
| `Doctor__c` | `Medical_Registration_Number__c` | **Live** | Text(30), Uniq, ExtID | `MED-1001` – `MED-1005` | **REUSE** *(Skillwallet mandatory key)* |
| `Doctor_Schedule__c` | `Schedule_External_ID__c` | **Live** | Text(40), Uniq, ExtID | *(existing 10 records)* | **REUSE** *(do NOT create `Schedule_Code__c`)* |
| `Contact` *(Patient)* | `Medical_Record_Number__c` | **Live** | Text(30), Uniq, ExtID | *(existing 11 records)* | **REUSE** *(do NOT create `Patient_Code__c`)* |
| `Lab_Test__c` | `Test_Code__c` | **Live** | Text(30), Uniq, ExtID | *(existing 10 records)* | **REUSE** |
| `Lab_Order__c` | `External_Lab_Reference__c` | **Live** | Text(50), Uniq, ExtID | *(0 records)* | **REUSE** *(do NOT create `Order_Code__c`)* |
| `Appointment__c` | *(none)* | Missing | Text(40), Uniq, ExtID | `APT-YYYYMMDD-0001` | **ADD** `Appointment_Code__c` |
| `Invoice__c` | *(none)* | Missing | Text(40), Uniq, ExtID | `INV-YYYY-00001` | **ADD** `Invoice_Number__c` |
| `Invoice_Line__c` | *(none)* | Missing | Text(40), Uniq, ExtID | `ILI-YYYY-00001-01` | **ADD** `Line_Item_Code__c` |
| `Payment__c` *(new)* | *(new object)* | New | Text(50), Uniq, ExtID | `PAY-YYYY-00001-01` | **ADD** `Payment_Reference__c` |
| `Consultation_Note__c` | *(none)* | Optional | Text(40), Uniq, ExtID | `NOTE-00001` | **Optional** (add only if CSV import needed) |

## 2. Data Loader Doctor Schedule Linking (Verified Against Live Org)

Because `Doctor__c.Medical_Registration_Number__c` (`Text(30)`, Unique, External ID) and `Doctor_Schedule__c.Schedule_External_ID__c` (`Text(40)`, Unique, External ID) **already exist**, Data Loader schedule upsert works directly:

- **Target Object:** `Doctor_Schedule__c`
- **Operation:** `Upsert`
- **Match Field:** `Schedule_External_ID__c`
- **Doctor Parent Link:** **`Doctor__r.Medical_Registration_Number__c`** (`.sdl`: `Doctor_Medical_Reg_No=Doctor__r\:Medical_Registration_Number__c`)
- **Existing Doctor Keys to Respect:** `MED-1001` through `MED-1005` are already populated; new doctor imports should continue sequentially (`MED-1006`–`MED-1020`) to reach 20 doctors cleanly without duplicates.
