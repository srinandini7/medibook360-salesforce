# MediBook 360 — Schema Reconciliation Report (Option A)

**Date:** 2026-12-29  
**Target Org:** `MediBook360Org` (`00DgK00000l2sinUAA`, API `68.0`)  
**Mode:** Design & Reconciliation Only (Zero Salesforce modifications performed)  
**Approved Strategy:** **Option A — Extend Existing MediBook 360 Schema**

---

## 1. Existing Record Preservation Baseline (42 Records)

| Object API Name | Existing Record Count | Status |
| :--- | :---: | :--- |
| `Hospital__c` | **2** | Preserved (`HOSP-002`, `HOSP-003`) |
| `Department__c` | **4** | Preserved (`DEPT-001` – `DEPT-004`) |
| `Doctor__c` | **5** | Preserved (`MED-1001` – `MED-1005`) |
| `Doctor_Schedule__c` | **10** | Preserved |
| `Appointment__c` | 0 | Preserved |
| `Lab_Test__c` | **10** | Preserved |
| `Invoice__c` | 0 | Preserved |
| `Lab_Order__c` | 0 | Preserved |
| `Invoice_Line__c` | 0 | Preserved |
| `Consultation_Note__c` | 0 | Preserved |
| `Contact` *(Patient)* | **11** | Preserved |
| **Total Existing Records** | **42** | **100% Untouched** |

---

## 2. Patient Model Decision

- **Decision:** Retain standard **`Contact`** as the canonical Patient record.
- **Evidence:**
  - `Appointment__c.Patient__c` already references `Contact` (`required: true`).
  - `Invoice__c.Patient__c` already references `Contact`.
  - `Contact` already carries **9 MediBook custom fields**, including `Medical_Record_Number__c` (Unique, External ID, `Text(30)`), `Date_of_Birth__c`, `Blood_Group__c`, `Emergency_Contact_Phone__c`, `Patient_Type__c`, `No_show_Count__c`, `PIN_Lookup_Status__c`, `Age_in_Completed_Years__c`, and `DOB_Match_Key__c`.
  - Duplicate rule `Contact.Patient_Duplicate_Alert` already exists.
- **Result:** **Do NOT create `Patient__c`** unless the complete Skillwallet assignment explicitly mandates that exact custom object API name (flagged for human confirmation in Section 6).

---

## 3. Object Reconciliation Decisions

| Phase 2 Proposed Object | Existing Org Object | Decision | Rationale |
| :--- | :--- | :--- | :--- |
| `Hospital__c` | `Hospital__c` (2 recs) | **REUSE & EXTEND** | Add missing non-conflicting fields (`Address__c`, `City__c`, `Postal_Code__c`, `Email__c`, `Hospital_Type__c`, `Bed_Capacity__c`, `Is_Active__c`). |
| `Department__c` | `Department__c` (4 recs) | **REUSE & EXTEND** | Keep `Hospital__c` and `Head_of_Department__c` (`User` lookup). Add `Specialty__c`, `Description__c`, `Extension_Number__c`, `Is_Active__c`. |
| `Doctor__c` | `Doctor__c` (5 recs) | **REUSE & EXTEND** | Keep `Medical_Registration_Number__c` (`Text(30)`), `Department__c`, `Specialisation__c`, `Active__c`, `User__c`, `Follow_up_Fee__c`, `Slot_Length_in_Minutes__c`, `Languages__c`. Add `Email__c`, `Phone__c`, `Qualification__c`, `Years_of_Experience__c`, `Status__c`. |
| `Doctor_Schedule__c` | `Doctor_Schedule__c` (10 recs) | **REUSE & EXTEND** | Keep `Schedule_External_ID__c`, `Day_of_Week__c`, `Break_Start__c`, `Break_End__c`. Add optional `Hospital__c`, `Department__c`, `Schedule_Date__c`, `Max_Appointments__c`, `Booked_Count__c`, `Status__c` only if needed for dated slots. |
| `Patient__c` | `Contact` (11 recs) | **REUSE `Contact`** | Do **not** create duplicate `Patient__c` object. Add only missing optional fields (`Allergies__c`, `Emergency_Contact_Name__c`, `Insurance_Provider__c`, `Insurance_Policy_Number__c`) if required. |
| `Appointment__c` | `Appointment__c` (0 recs) | **REUSE & EXTEND** | Keep `Patient__c` → `Contact`, `Doctor__c`, `Start__c`, `End__c`, `Type__c`, `Status__c`, `Booking_Channel__c`, `Meeting_Link__c`, and existing roll-up/count fields. Add optional `Hospital__c`, `Department__c`, `Doctor_Schedule__c`, `Appointment_Code__c` (External ID). |
| `Lab_Test__c` | `Lab_Test__c` (10 recs) | **REUSE & EXTEND** | Keep `Test_Code__c`, `Price__c`, `Sample_Type__c`, `Expected_Turnaround_Hours__c`. Add `Category__c`, `Description__c`, `Is_Active__c`. |
| `Test_Order__c` | `Lab_Order__c` (0 recs) | **REUSE `Lab_Order__c`** | Avoid duplicate lab-order objects. Reuse `External_Lab_Reference__c` as External ID. Add optional `Ordered_By__c` (`Doctor__c`), `Order_Date__c`, `Price_At_Order__c`. |
| `Invoice__c` | `Invoice__c` (0 recs) | **REUSE & EXTEND** | Keep `Patient__c` → `Contact`, `Appointment__c`, `Subtotal__c`, `Net_Payable__c`, `Amount_Paid__c`, `Balance_Due__c`, `Waiver__c`, `Waiver_Approved__c`, `Payment_Mode__c`. Add `Invoice_Number__c` (External ID), `Hospital__c`, `Due_Date__c`, `Tax_Amount__c`. |
| `Invoice_Line_Item__c` | `Invoice_Line__c` (0 recs) | **REUSE `Invoice_Line__c`** | Avoid duplicate invoice-line objects. Keep existing `Invoice__c` lookup. Add `Line_Item_Code__c` (External ID), `Lab_Test__c`, `Lab_Order__c`. |
| *(merged field)* | `Consultation_Note__c` (0 recs) | **REUSE `Consultation_Note__c`** | Existing dedicated clinical note object is **better** for security/FLS isolation than storing notes on `Appointment__c`. |
| `Hospital_Doctor__c` | *(none)* | **DEFER (Optional)** | Do **not** create automatically. Create only if multi-hospital doctor assignment is confirmed as required. |
| `Payment__c` | *(none)* | **PROPOSED NEW** | Strongly recommended to support multiple/partial payments per `Invoice__c` (currently `Invoice__c` only has a single `Payment_Mode__c` and `Amount_Paid__c`). |

---

## 4. Field Conflict Resolutions (All 5 Mandatory Evaluations)

### Conflict 1: `Hospital__c.State__c`
- **Existing:** `Picklist` (length 255, optional)
- **Proposed (Phase 2):** `Text(80)` (optional)
- **Existing Record Compatibility:** 2 existing records (`HOSP-002`, `HOSP-003`) may hold picklist values.
- **Skillwallet Impact:** Neutral; picklist actually improves data consistency for state/region filtering.
- **Recommended Solution:** **Keep existing `Picklist`**. Do not convert to `Text`. Add missing picklist values if needed.
- **Deployment Risk:** **None** (no field type change).

### Conflict 2: `Doctor__c.Medical_Registration_Number__c`
- **Existing:** `Text(30)`, Unique, External ID, optional (`nillable: true`)
- **Proposed (Phase 2):** `Text(40)`, Unique, External ID, required
- **Existing Record Compatibility:** 5 existing records use format `MED-1001`–`MED-1005` (8 chars — easily fits in 30).
- **Skillwallet Impact:** Fully satisfies `Doctor__r.Medical_Registration_Number__c` schedule-import linking!
- **Recommended Solution:** **Keep `Text(30)`, Unique, External ID**. Enforce non-blank via Validation Rule rather than forcing a schema change immediately (or extend length `30 → 40` safely later only if longer codes appear).
- **Deployment Risk:** **Low / None** (non-destructive if unchanged).

### Conflict 3: `Department__c.Head_of_Department__c`
- **Existing:** Lookup → **`User`** (optional)
- **Proposed (Phase 2):** Lookup → **`Doctor__c`** (optional)
- **Existing Record Compatibility:** 4 existing records exist; changing lookup target requires deleting and recreating the field (destructive!).
- **Skillwallet Impact:** Low — Skillwallet schedule/department imports do not require `Head_of_Department__c` to point to `Doctor__c`.
- **Recommended Solution:** **Keep existing `Head_of_Department__c` → `User`**. If linking to `Doctor__c` is later required, add a *separate* optional field (e.g., `Lead_Doctor__c` → `Doctor__c`) rather than deleting `Head_of_Department__c`.
- **Deployment Risk:** **None** when retained (avoiding destructive delete/recreate).

### Conflict 4: `Doctor_Schedule__c`
- **Existing:** `Day_of_Week__c` (Picklist), `Start_Time__c` (Time), `End_Time__c` (Time), `Break_Start__c` (Time), `Break_End__c` (Time), `Schedule_External_ID__c` (`Text(40)`, Unique, External ID). 10 live records.
- **Proposed (Phase 2):** `Schedule_Date__c` (Date), `Schedule_Code__c` (`Text(40)`, Unique, External ID), `Hospital__c`, `Department__c`, `Max_Appointments__c`, `Booked_Count__c`, `Status__c`.
- **Existing Record Compatibility:** 10 existing records already use recurring weekly schedules (`Day_of_Week__c`) and `Schedule_External_ID__c`.
- **Skillwallet Impact:** **High** — Data Loader schedule upsert works cleanly using existing **`Schedule_External_ID__c`** + **`Doctor__r.Medical_Registration_Number__c`**!
- **Recommended Solution:** **Keep all existing fields and `Schedule_External_ID__c`** as the canonical schedule External ID. Do **not** create `Schedule_Code__c`. Add optional `Hospital__c`, `Department__c`, `Max_Appointments__c`, `Booked_Count__c`, `Status__c`, and `Schedule_Date__c` (nullable) only if dated override slots are required.
- **Deployment Risk:** **Low** (purely additive optional fields; zero impact on existing 10 records).

### Conflict 5: `Appointment__c`
- **Existing:** `Start__c` (`DateTime`), `End__c` (`DateTime`), 0 records.
- **Proposed (Phase 2):** `Appointment_Date__c` (`Date`), `Appointment_Start_Time__c` (`Time`), `Appointment_End_Time__c` (`Time`).
- **Existing Record Compatibility:** 0 records exist, but existing schema already has `Duration_in_Minutes__c` and `Start__c`/`End__c` `DateTime` — which is actually **superior** for conflict detection and timezone-safe calendar rendering!
- **Skillwallet Impact:** Positive — `DateTime` simplifies LWC calendar integration and SOQL overlap checks.
- **Recommended Solution:** **Keep `Start__c` and `End__c` (`DateTime`)**. Do **not** add redundant `Appointment_Date__c` / `Time` fields. Use formulas if date-only grouping is needed in reports.
- **Deployment Risk:** **None**.

---

## 5. Skillwallet Compliance Matrix

| Category | Item | Status in Existing Org |
| :--- | :--- | :--- |
| **A. Confirmed Skillwallet Criteria** | 3 Hospitals (`Hospital__c`) | **2/3 present** (`HOSP-002`, `HOSP-003`; 1 remaining to import later) |
| | 12 Departments (`Department__c`) | **4/12 present** (`DEPT-001`–`DEPT-004`; 8 remaining) |
| | 20 Doctors (`Doctor__c`) | **5/20 present** (`MED-1001`–`MED-1005`; 15 remaining) |
| | 80 Doctor Schedules (`Doctor_Schedule__c`) | **10/80 present** (70 remaining) |
| | 25 Lab Tests (`Lab_Test__c`, *pending confirmation*) | **10/25 present** (15 remaining if 25 confirmed) |
| | External IDs & Upsert | **Ready** (`Hospital_Code__c`, `Department_Code__c`, `Medical_Registration_Number__c`, `Schedule_External_ID__c`, `Test_Code__c`, `Contact.Medical_Record_Number__c`, `Lab_Order__c.External_Lab_Reference__c`) |
| | Doctor link via `Medical_Registration_Number__c` | **Ready** (`Doctor__c.Medical_Registration_Number__c` is Unique, External ID) |
| | Matching Rules & Duplicate Rules | **Partially present** (`Contact.Patient_Duplicate_Alert` exists; review active state & add rules for `Doctor__c` / `Hospital__c`) |
| **B. Existing Implementation** | `Consultation_Note__c`, `Lab_Order__c`, `Invoice_Line__c`, `Contact` as Patient | Already built and clean |
| **C. Proposed Additions** | `Payment__c` (multi-payment), 4 Permission Sets, MediBook 360 App, Validation Rules | Safe additive deployment |
| **D. Unresolved** | Exact `Lab_Test__c` count (25?), whether `Patient__c` custom object name is ever required, `Hospital_Doctor__c` need | Pending user / full assignment confirmation |

---

## 6. Unresolved Questions

1. Confirm `Patient__c` is **not** strictly required by name in the Skillwallet grading rubric (i.e., retaining `Contact` is acceptable).
2. Confirm exact `Lab_Test__c` target count (25).
3. Confirm whether `Payment__c` should be added for multi-payment tracking alongside `Invoice__c.Payment_Mode__c` / `Amount_Paid__c`.
4. Confirm whether `Hospital_Doctor__c` junction object is needed for multi-hospital doctors.
5. Inspect `Contact.Patient_Duplicate_Alert` active state via `sf project retrieve start` before designing any additional duplicate rule on `Contact`.
