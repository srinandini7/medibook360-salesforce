# MediBook 360 — Phase 3 Existing Metadata Inventory

**Inspection Date:** 2026-12-29  
**Target Org:** `MediBook360Org`  
**Verified Org ID:** `00DgK00000l2sinUAA`  
**API Version:** `68.0`  
**Instance URL:** `https://orgfarm-d23294b7f1-dev-ed.develop.my.salesforce.com`  
**Global Default `target-org`:** `MediBook360Org`  
**Result:** **CONFLICTS DETECTED — DEPLOYMENT HALTED SAFELY**

> No Salesforce metadata or records were modified, overwritten, or deleted during this inspection.

---

## 1. Executive Summary

`MediBook360Org` is **not** a blank Developer Edition org. It already contains **10 custom objects** from an earlier/existing MediBook-style schema, including **31 custom object records** and **11 `Contact` records** (with an active/existing duplicate rule `Contact.Patient_Duplicate_Alert`).

**7 of the 12** approved Phase 2 custom objects collide directly by API name with existing objects in the org, and several existing fields have **incompatible types or relationship targets** (most notably `Appointment__c.Patient__c` and `Invoice__c.Patient__c` referencing `Contact` instead of `Patient__c`, and `Department__c.Head_of_Department__c` referencing `User` instead of `Doctor__c`).

---

## 2. Existing Custom Objects & Record Counts

| Existing Object API Name | Custom Fields | Record Count | Collision Status vs Phase 2 Schema |
| :--- | :---: | :---: | :--- |
| `Hospital__c` | 4 | **2** | **DIRECT COLLISION** (`Hospital__c`) |
| `Department__c` | 4 | **4** | **DIRECT COLLISION** (`Department__c`) |
| `Doctor__c` | 9 | **5** | **DIRECT COLLISION** (`Doctor__c`) |
| `Doctor_Schedule__c` | 7 | **10** | **DIRECT COLLISION** (`Doctor_Schedule__c`) |
| `Appointment__c` | 14 | 0 | **DIRECT COLLISION** (`Appointment__c`) |
| `Lab_Test__c` | 4 | **10** | **DIRECT COLLISION** (`Lab_Test__c`) |
| `Invoice__c` | 11 | 0 | **DIRECT COLLISION** (`Invoice__c`) |
| `Lab_Order__c` | 8 | 0 | **Overlap / Analog** to `Test_Order__c` |
| `Invoice_Line__c` | 6 | 0 | **Overlap / Analog** to `Invoice_Line_Item__c` |
| `Consultation_Note__c` | 5 | 0 | **Overlap / Analog** to `Appointment__c.Consultation_Notes__c` |
| `Contact` *(standard)* | — | **11** | Used as Patient (`Contact.Patient_Duplicate_Alert`) |

---

## 3. Existing Object Fields & Key Conflicts

### `Hospital__c` (2 records)
- Existing: `Hospital_Code__c` (Text 20, Req, Unique, ExtID), `Country__c` (Picklist), `State__c` (Picklist), `Phone__c` (Phone)
- **Conflict:** Phase 2 defined `State__c` as `Text(80)` (existing is `Picklist`); Phase 2 expects `City__c`, `Address__c`, `Postal_Code__c`, `Email__c`, `Hospital_Type__c`, `Bed_Capacity__c`, `Is_Active__c`.

### `Department__c` (4 records)
- Existing: `Floor__c` (Number), `Head_of_Department__c` (Lookup → **`User`**), `Hospital__c` (Lookup → `Hospital__c`, Req), `Department_Code__c` (Text 30, Unique, ExtID)
- **Conflict:** `Head_of_Department__c` already points to `User` (cannot change lookup target to `Doctor__c` without deleting/replacing the field); `Floor__c` vs `Floor_Number__c`.

### `Doctor__c` (5 records)
- Existing: `Department__c` (Lookup → `Department__c`), `Specialisation__c` (Text 100), `Consultation_Fee__c` (Currency), `Follow_up_Fee__c` (Currency), `Slot_Length_in_Minutes__c` (Number), `Languages__c` (Multipicklist), `User__c` (Lookup → `User`), `Active__c` (Checkbox, Req), `Medical_Registration_Number__c` (Text 30, Unique, ExtID)
- **Conflict:** `Medical_Registration_Number__c` length is `30` (Phase 2: `40`); uses `Specialisation__c` (Text) vs `Specialization__c` (Picklist), `Department__c` vs `Primary_Department__c`, `Active__c` vs `Is_Active__c`.

### `Doctor_Schedule__c` (10 records)
- Existing: `Doctor__c` (Lookup → `Doctor__c`, Req), `Start_Time__c` (Time), `End_Time__c` (Time), `Break_Start__c` (Time), `Break_End__c` (Time), `Day_of_Week__c` (Picklist), `Schedule_External_ID__c` (Text 40, Unique, ExtID)
- **Conflict:** Models recurring weekly shifts (`Day_of_Week__c` + `Break_Start__c`/`Break_End__c`) instead of dated shifts (`Schedule_Date__c`), and uses `Schedule_External_ID__c` instead of `Schedule_Code__c`.

### `Appointment__c` (0 records)
- Existing: `Patient__c` (Lookup → **`Contact`**, Req), `Doctor__c` (Lookup → `Doctor__c`, Req), `Start__c` (DateTime), `End__c` (DateTime), `Type__c` (Picklist), `Status__c` (Picklist), `Reason_for_Visit__c` (Long Text 32768), `Booking_Channel__c` (Picklist), `Has_Lab_Orders__c` (Checkbox, Req), `Duration_in_Minutes__c` (Number), `Hospital_Name__c` (Text Formula 1300), `Lab_Orders_Count__c` (Number), `Pending_Results__c` (Number), `Meeting_Link__c` (URL)
- **Conflict:** `Patient__c` points to **`Contact`** (NOT `Patient__c`!). Uses `Start__c`/`End__c` DateTime instead of Date + Time fields. `Reason_for_Visit__c` is Long Text (32768) vs Text Area (255).

### `Lab_Test__c` (10 records)
- Existing: `Test_Code__c` (Text 30, Unique, ExtID), `Price__c` (Currency), `Sample_Type__c` (Picklist), `Expected_Turnaround_Hours__c` (Number)
- **Conflict:** Uses `Price__c` vs `Standard_Price__c`, `Expected_Turnaround_Hours__c` vs `Turnaround_Time_Hours__c`.

### `Lab_Order__c` (0 records)
- Existing: `Appointment__c` (Lookup → `Appointment__c`, Req), `Lab_Test__c` (Lookup → `Lab_Test__c`, Req), `Status__c` (Picklist), `Result_Value__c` (Text 255), `Reference_Range__c` (Text 255), `Result_Received_At__c` (DateTime), `External_Lab_Reference__c` (Text 50, Unique, ExtID), `Actual_Turnaround_Hours__c` (Number)
- **Note:** Functional equivalent of Phase 2's `Test_Order__c`.

### `Invoice__c` (0 records)
- Existing: `Patient__c` (Lookup → **`Contact`**), `Appointment__c` (Lookup → `Appointment__c`), `Invoice_Date__c` (Date), `Status__c` (Picklist), `Waiver__c` (Percent), `Waiver_Approved__c` (Checkbox, Req), `Payment_Mode__c` (Picklist), `Amount_Paid__c` (Currency), `Subtotal__c` (Currency), `Net_Payable__c` (Currency), `Balance_Due__c` (Currency)
- **Conflict:** `Patient__c` points to **`Contact`** (NOT `Patient__c`!). Uses `Subtotal__c` / `Amount_Paid__c` vs `Subtotal_Amount__c` / `Paid_Amount__c`.

### `Invoice_Line__c` (0 records)
- Existing: `Invoice__c` (Lookup → `Invoice__c`, Req), `Line_Type__c` (Picklist), `Description__c` (Text 255), `Quantity__c` (Number), `Unit_Price__c` (Currency), `Line_Total__c` (Currency)
- **Note:** Functional equivalent of Phase 2's `Invoice_Line_Item__c`.

### `Consultation_Note__c` (0 records)
- Existing: `Appointment__c` (Lookup → `Appointment__c`), `Diagnosis__c` (Text 255), `Clinical_Notes__c` (Long Text 32768), `Follow_up_Required__c` (Checkbox, Req), `Follow_up_In_Days__c` (Number)
- **Note:** Separate object rather than a field on `Appointment__c`.

---

## 4. Other Existing Metadata

- **Custom Apps:** Only `devedapp__Developer_Edition` (no MediBook 360 app exists yet).
- **Custom Tabs:** Tabs already exist for all 10 existing custom objects (`Hospital__c`, `Department__c`, `Doctor__c`, `Doctor_Schedule__c`, `Appointment__c`, `Lab_Test__c`, `Lab_Order__c`, `Invoice__c`, `Invoice_Line__c`, `Consultation_Note__c`) plus 5 `devedapp__*` tabs.
- **Permission Sets:** Only platform/Developer Edition sets (`devedapp__Developer_Edition`, `Experience_Profile_Manager`, `sfdc_*`). No MediBook 360 permission sets exist yet.
- **Matching Rules:** Standard objects only (`Account`, `Address`, `Contact`, `ContactPointEmail`, `ContactPointPhone`, `Individual`, `Lead`).
- **Duplicate Rules:** `Account.Standard_Account_Duplicate_Rule`, **`Contact.Patient_Duplicate_Alert`**, `Contact.Standard_Contact_Duplicate_Rule`, `Lead.Standard_Lead_Duplicate_Rule`.
- **Validation Rules:** None found.

---

## 5. Recommended Options for User Decision

| Option | Description | Impact |
| :--- | :--- | :--- |
| **Option A (Recommended)** | **Align & extend the existing org schema** (keep `Contact` as Patient, reuse `Hospital__c`, `Department__c`, `Doctor__c`, `Doctor_Schedule__c`, `Appointment__c`, `Lab_Test__c`, `Lab_Order__c`, `Invoice__c`, `Invoice_Line__c`, `Consultation_Note__c`; add missing fields, `Hospital_Doctor__c`, `Payment__c`, Permission Sets, App, Validation/Matching/Duplicate Rules). | Preserves all **42 existing records** (31 custom + 11 `Contact`); zero destructive changes; directly matches existing Skillwallet setup. |
| **Option B** | Deploy the Phase 2 schema under a distinct prefix (e.g., `MB_Hospital__c`, `MB_Doctor__c`, etc.) alongside the existing objects. | Leaves existing objects untouched, but duplicates concepts in the same org. |
| **Option C** | Connect a **brand-new blank Developer Edition Org** and deploy the exact Phase 2 schema (`Hospital__c`, `Patient__c`, etc.) as originally designed. | Zero conflicts, cleanest 1:1 match with Phase 2 docs, does not touch `MediBook360Org`. |
