# MediBook 360 — External ID Strategy

Every custom object in MediBook 360 carries a dedicated **Unique, Case-Insensitive External ID** field to guarantee idempotent CSV imports, safe repeat upserts, and reliable parent linking in Data Loader and Data Import Wizard.

## 1. External ID Inventory (12 Fields)

| Object | Field API Name | Data Type | External ID | Unique | Case-Sensitive | Example Value | Upsert Behavior |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Hospital__c` | `Hospital_Code__c` | Text(20) | Yes | Yes | No | `HOSP-001` | Inserts new code; updates existing hospital. |
| `Department__c` | `Department_Code__c` | Text(30) | Yes | Yes | No | `DEPT-H01-CARD` | Inserts new code; updates existing department. |
| `Doctor__c` | `Medical_Registration_Number__c` | Text(40) | Yes | Yes | No | `MCI-2024-00101` | **Skillwallet mandatory key.** Uniquely identifies doctors for upsert and schedule linking. |
| `Hospital_Doctor__c` | `Hospital_Doctor_Code__c` | Text(40) | Yes | Yes | No | `HD-H01-00101` | Prevents duplicate hospital-doctor assignments on re-import. |
| `Doctor_Schedule__c` | `Schedule_Code__c` | Text(40) | Yes | Yes | No | `SCH-00101-20260105-AM` | Inserts new shift/slot; updates existing capacity/status. |
| `Patient__c` | `Patient_Code__c` | Text(30) | Yes | Yes | No | `PAT-000101` | Safe upsert key for patient migration. |
| `Appointment__c` | `Appointment_Code__c` | Text(40) | Yes | Yes | No | `APT-20260105-0001` | Enables idempotent appointment import/integration. |
| `Lab_Test__c` | `Test_Code__c` | Text(30) | Yes | Yes | No | `LAB-CBC-001` | Inserts new catalog test; updates price/description. |
| `Test_Order__c` | `Order_Code__c` | Text(40) | Yes | Yes | No | `ORD-20260105-0001` | Enables safe test-order upsert. |
| `Invoice__c` | `Invoice_Number__c` | Text(40) | Yes | Yes | No | `INV-2026-00001` | Unique legal/accounting invoice identifier. |
| `Invoice_Line_Item__c` | `Line_Item_Code__c` | Text(40) | Yes | Yes | No | `ILI-2026-00001-01` | Prevents duplicate line items on invoice re-import. |
| `Payment__c` | `Payment_Reference__c` | Text(50) | Yes | Yes | No | `PAY-2026-00001-01` | Prevents double-posting payments on retry. |

## 2. Case Sensitivity Rationale

All 12 External IDs are configured as **Case-Insensitive** (`unique: true`, `caseSensitive: false`) so accidental casing differences (e.g., `mci-2024-00101` vs `MCI-2024-00101`) never create duplicate records during CSV imports.

## 3. Data Loader Relationship Syntax — Linking `Doctor_Schedule__c` to `Doctor__c`

During **Data Loader Upsert** on `Doctor_Schedule__c`:

- **Matching field for `Doctor_Schedule__c`:** `Schedule_Code__c`
- **Parent Lookup External ID matching:**
  - `Doctor__c` matched via **`Doctor__r.Medical_Registration_Number__c`** (`Doctor__c` -> `Medical_Registration_Number__c`)
  - `Hospital__c` matched via **`Hospital__r.Hospital_Code__c`** (`Hospital__c` -> `Hospital_Code__c`)
  - `Department__c` matched via **`Department__r.Department_Code__c`** (`Department__c` -> `Department_Code__c`)

### Sample Data Loader CSV Mapping (`.sdl` / Column Header Mapping)

| CSV Column Header | Salesforce Target Field / Relationship |
| :--- | :--- |
| `Schedule_Code__c` | `Schedule_Code__c` (Upsert Key) |
| `Name` | `Name` |
| `Doctor_Medical_Reg_No` | `Doctor__r.Medical_Registration_Number__c` |
| `Hospital_Code` | `Hospital__r.Hospital_Code__c` |
| `Department_Code` | `Department__r.Department_Code__c` |
| `Schedule_Date__c` | `Schedule_Date__c` |
| `Start_Time__c` | `Start_Time__c` |
| `End_Time__c` | `End_Time__c` |
| `Slot_Duration_Minutes__c` | `Slot_Duration_Minutes__c` |
| `Max_Appointments__c` | `Max_Appointments__c` |
| `Booked_Count__c` | `Booked_Count__c` |
| `Status__c` | `Status__c` |

### Data Loader SDL Mapping Syntax Example

```text
Schedule_Code__c=Schedule_Code__c
Name=Name
Doctor_Medical_Reg_No=Doctor__r\:Medical_Registration_Number__c
Hospital_Code=Hospital__r\:Hospital_Code__c
Department_Code=Department__r\:Department_Code__c
Schedule_Date__c=Schedule_Date__c
Start_Time__c=Start_Time__c
End_Time__c=End_Time__c
Slot_Duration_Minutes__c=Slot_Duration_Minutes__c
Max_Appointments__c=Max_Appointments__c
Booked_Count__c=Booked_Count__c
Status__c=Status__c
```

## 4. Upsert Safety Rules

1. **Never match on Salesforce `Id` for CSV master imports** — use External IDs so CSVs stay portable across orgs.
2. **Every parent record must exist before child upsert** — missing parent External IDs fail the child row cleanly without creating orphans.
3. **Re-import test:** Re-running the same CSV with `Upsert` must produce `0` new records and update existing rows idempotently.
