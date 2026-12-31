# MediBook 360 — Existing to Target Field Mapping (Option A)

Field-by-field comparison between the live `MediBook360Org` schema and the Phase 2 baseline design.

*Legend: `REUSE` = Keep existing field as-is | `ADD` = Proposed new non-conflicting field | `SKIP` = Not needed (covered by existing field).*

---

## 1. `Hospital__c` (2 existing records)

| Phase 2 Field | Existing Org Field | Existing Type | Action | Notes |
| :--- | :--- | :--- | :---: | :--- |
| `Hospital_Code__c` | `Hospital_Code__c` | Text(20), Req, Uniq, ExtID | `REUSE` | Exact match |
| `State__c` | `State__c` | Picklist | `REUSE` | Keep Picklist; do not change to Text |
| `Phone__c` | `Phone__c` | Phone | `REUSE` | Exact match |
| — | `Country__c` | Picklist | `REUSE` | Retain existing field |
| `Address__c` | — | — | `ADD` | Optional Text Area(255) |
| `City__c` | — | — | `ADD` | Optional Text(80) (nullable for existing 2 recs) |
| `Postal_Code__c` | — | — | `ADD` | Optional Text(20) |
| `Email__c` | — | — | `ADD` | Optional Email |
| `Hospital_Type__c` | — | — | `ADD` | Optional Picklist |
| `Bed_Capacity__c` | — | — | `ADD` | Optional Number(6,0) |
| `Is_Active__c` | — | — | `ADD` | Checkbox (default `true`) |

## 2. `Department__c` (4 existing records)

| Phase 2 Field | Existing Org Field | Existing Type | Action | Notes |
| :--- | :--- | :--- | :---: | :--- |
| `Department_Code__c` | `Department_Code__c` | Text(30), Uniq, ExtID | `REUSE` | Exact match |
| `Hospital__c` | `Hospital__c` | Lookup(`Hospital__c`), Req | `REUSE` | Exact match |
| `Floor_Number__c` | `Floor__c` | Number | `REUSE` | Reuse `Floor__c` |
| `Head_Of_Department__c` | `Head_of_Department__c` | Lookup(`User`) | `REUSE` | Keep `User` target; do not delete |
| `Specialty__c` | — | — | `ADD` | Optional Text(100) |
| `Description__c` | — | — | `ADD` | Optional Long Text Area(1000) |
| `Extension_Number__c` | — | — | `ADD` | Optional Text(20) |
| `Is_Active__c` | — | — | `ADD` | Checkbox (default `true`) |

## 3. `Doctor__c` (5 existing records)

| Phase 2 Field | Existing Org Field | Existing Type | Action | Notes |
| :--- | :--- | :--- | :---: | :--- |
| `Medical_Registration_Number__c` | `Medical_Registration_Number__c` | Text(30), Uniq, ExtID | `REUSE` | Mandatory Skillwallet key (`MED-1001`–`MED-1005`) |
| `Primary_Department__c` | `Department__c` | Lookup(`Department__c`) | `REUSE` | Reuse existing lookup |
| `Specialization__c` | `Specialisation__c` | Text(100) | `REUSE` | Reuse existing field |
| `Consultation_Fee__c` | `Consultation_Fee__c` | Currency | `REUSE` | Exact match |
| `Is_Active__c` | `Active__c` | Checkbox, Req | `REUSE` | Reuse existing field |
| `Slot_Duration_Minutes__c` *(on sched)* | `Slot_Length_in_Minutes__c` | Number | `REUSE` | Already modeled on `Doctor__c` |
| — | `Follow_up_Fee__c` | Currency | `REUSE` | Retain existing field |
| — | `Languages__c` | Multipicklist | `REUSE` | Retain existing field |
| — | `User__c` | Lookup(`User`) | `REUSE` | Essential for Apex sharing to Doctors |
| `Email__c` | — | — | `ADD` | Optional Email |
| `Phone__c` | — | — | `ADD` | Optional Phone |
| `Qualification__c` | — | — | `ADD` | Optional Text(120) |
| `Years_of_Experience__c` | — | — | `ADD` | Optional Number(2,0) |
| `Status__c` | — | — | `ADD` | Optional Picklist (`Active`, `On Leave`, `Inactive`) |

## 4. `Doctor_Schedule__c` (10 existing records)

| Phase 2 Field | Existing Org Field | Existing Type | Action | Notes |
| :--- | :--- | :--- | :---: | :--- |
| `Schedule_Code__c` | `Schedule_External_ID__c` | Text(40), Uniq, ExtID | `REUSE` | Canonical schedule External ID |
| `Doctor__c` | `Doctor__c` | Lookup(`Doctor__c`), Req | `REUSE` | Link via `Doctor__r.Medical_Registration_Number__c` |
| `Start_Time__c` | `Start_Time__c` | Time | `REUSE` | Exact match |
| `End_Time__c` | `End_Time__c` | Time | `REUSE` | Exact match |
| — | `Day_of_Week__c` | Picklist | `REUSE` | Existing recurring schedule model |
| — | `Break_Start__c` / `Break_End__c` | Time | `REUSE` | Retain existing break windows |
| `Hospital__c` | — | — | `ADD` | Optional Lookup(`Hospital__c`) for multi-hospital clarity |
| `Department__c` | — | — | `ADD` | Optional Lookup(`Department__c`) |
| `Schedule_Date__c` | — | — | `ADD` | Optional Date (nullable; for date-specific overrides only) |
| `Max_Appointments__c` | — | — | `ADD` | Optional Number(3,0) |
| `Booked_Count__c` | — | — | `ADD` | Optional Number(3,0) |
| `Status__c` | — | — | `ADD` | Optional Picklist (`Available`, `Full`, `Blocked`, `Cancelled`) |

## 5. `Contact` as Patient (11 existing records)

| Phase 2 `Patient__c` Field | Existing `Contact` Field | Existing Type | Action | Notes |
| :--- | :--- | :--- | :---: | :--- |
| `Patient_Code__c` | `Medical_Record_Number__c` | Text(30), Uniq, ExtID | `REUSE` | Canonical patient External ID |
| `First_Name__c` / `Last_Name__c` | `FirstName` / `LastName` | Standard | `REUSE` | Standard Contact fields |
| `Email__c` / `Phone__c` | `Email` / `Phone` | Standard | `REUSE` | Standard Contact fields |
| `Address__c` | `MailingAddress` | Standard | `REUSE` | Standard Contact address |
| `Date_Of_Birth__c` | `Date_of_Birth__c` | Date | `REUSE` | Exact match |
| `Blood_Group__c` | `Blood_Group__c` | Picklist | `REUSE` | Exact match |
| `Emergency_Contact_Phone__c` | `Emergency_Contact_Phone__c` | Phone | `REUSE` | Exact match |
| — | `Patient_Type__c` | Picklist | `REUSE` | Retain |
| — | `No_show_Count__c` | Number | `REUSE` | Retain |
| — | `PIN_Lookup_Status__c` | Picklist | `REUSE` | Retain |
| — | `Age_in_Completed_Years__c` | Number | `REUSE` | Retain |
| — | `DOB_Match_Key__c` | Text(10) | `REUSE` | Retain (supports duplicate matching) |
| `Allergies__c` | — | — | `ADD` | Optional Long Text Area(1000) |
| `Emergency_Contact_Name__c` | — | — | `ADD` | Optional Text(120) |
| `Insurance_Provider__c` | — | — | `ADD` | Optional Text(100) |
| `Insurance_Policy_Number__c` | — | — | `ADD` | Optional Text(60) |

## 6. `Appointment__c` (0 existing records)

| Phase 2 Field | Existing Org Field | Existing Type | Action | Notes |
| :--- | :--- | :--- | :---: | :--- |
| `Patient__c` | `Patient__c` | Lookup(`Contact`), Req | `REUSE` | Retain `Contact` target |
| `Doctor__c` | `Doctor__c` | Lookup(`Doctor__c`), Req | `REUSE` | Exact match |
| `Appointment_Date__c` / `Start/End Time` | `Start__c` / `End__c` | DateTime | `REUSE` | Superior for overlap & calendar logic |
| `Status__c` | `Status__c` | Picklist | `REUSE` | Exact match |
| `Reason_For_Visit__c` | `Reason_for_Visit__c` | Long Text(32768) | `REUSE` | Retain larger capacity |
| — | `Type__c`, `Booking_Channel__c`, `Meeting_Link__c`, `Has_Lab_Orders__c`, `Duration_in_Minutes__c`, `Hospital_Name__c`, `Lab_Orders_Count__c`, `Pending_Results__c` | Various | `REUSE` | Retain all existing fields |
| `Appointment_Code__c` | — | — | `ADD` | Optional Text(40), Uniq, ExtID |
| `Doctor_Schedule__c` | — | — | `ADD` | Optional Lookup(`Doctor_Schedule__c`) |
| `Hospital__c` | — | — | `ADD` | Optional Lookup(`Hospital__c`) |
| `Department__c` | — | — | `ADD` | Optional Lookup(`Department__c`) |

## 7. `Lab_Test__c` (10 existing records)

| Phase 2 Field | Existing Org Field | Existing Type | Action | Notes |
| :--- | :--- | :--- | :---: | :--- |
| `Test_Code__c` | `Test_Code__c` | Text(30), Uniq, ExtID | `REUSE` | Exact match |
| `Standard_Price__c` | `Price__c` | Currency | `REUSE` | Reuse `Price__c` |
| `Sample_Type__c` | `Sample_Type__c` | Picklist | `REUSE` | Exact match |
| `Turnaround_Time_Hours__c` | `Expected_Turnaround_Hours__c` | Number | `REUSE` | Reuse existing field |
| `Category__c` | — | — | `ADD` | Optional Picklist |
| `Description__c` | — | — | `ADD` | Optional Long Text Area(1000) |
| `Is_Active__c` | — | — | `ADD` | Checkbox (default `true`) |

## 8. `Lab_Order__c` (0 existing records; replaces `Test_Order__c`)

| Phase 2 `Test_Order__c` Field | Existing `Lab_Order__c` Field | Existing Type | Action | Notes |
| :--- | :--- | :--- | :---: | :--- |
| `Order_Code__c` | `External_Lab_Reference__c` | Text(50), Uniq, ExtID | `REUSE` | Reuse existing External ID |
| `Appointment__c` | `Appointment__c` | Lookup(`Appointment__c`), Req | `REUSE` | Exact match |
| `Lab_Test__c` | `Lab_Test__c` | Lookup(`Lab_Test__c`), Req | `REUSE` | Exact match |
| `Status__c` | `Status__c` | Picklist | `REUSE` | Exact match |
| `Result_Summary__c` | `Result_Value__c` + `Reference_Range__c` | Text(255) | `REUSE` | Retain structured result fields |
| — | `Result_Received_At__c`, `Actual_Turnaround_Hours__c` | DateTime / Number | `REUSE` | Retain existing fields |
| `Ordered_By__c` | — | — | `ADD` | Optional Lookup(`Doctor__c`) |
| `Order_Date__c` | — | — | `ADD` | Optional DateTime |
| `Price_At_Order__c` | — | — | `ADD` | Optional Currency(10,2) |

## 9. `Invoice__c` (0 existing records)

| Phase 2 Field | Existing Org Field | Existing Type | Action | Notes |
| :--- | :--- | :--- | :---: | :--- |
| `Patient__c` | `Patient__c` | Lookup(`Contact`) | `REUSE` | Retain `Contact` target |
| `Appointment__c` | `Appointment__c` | Lookup(`Appointment__c`) | `REUSE` | Exact match |
| `Invoice_Date__c` | `Invoice_Date__c` | Date | `REUSE` | Exact match |
| `Status__c` | `Status__c` | Picklist | `REUSE` | Exact match |
| `Subtotal_Amount__c` | `Subtotal__c` | Currency | `REUSE` | Reuse existing field |
| `Paid_Amount__c` | `Amount_Paid__c` | Currency | `REUSE` | Reuse existing field |
| — | `Waiver__c`, `Waiver_Approved__c`, `Payment_Mode__c`, `Net_Payable__c`, `Balance_Due__c` | Various | `REUSE` | Retain existing billing fields |
| `Invoice_Number__c` | — | — | `ADD` | Optional Text(40), Uniq, ExtID |
| `Hospital__c` | — | — | `ADD` | Optional Lookup(`Hospital__c`) |
| `Due_Date__c` | — | — | `ADD` | Optional Date |
| `Tax_Amount__c` | — | — | `ADD` | Optional Currency(12,2) |

## 10. `Invoice_Line__c` (0 existing records; replaces `Invoice_Line_Item__c`)

| Phase 2 `Invoice_Line_Item__c` Field | Existing `Invoice_Line__c` Field | Existing Type | Action | Notes |
| :--- | :--- | :--- | :---: | :--- |
| `Invoice__c` | `Invoice__c` | Lookup(`Invoice__c`), Req | `REUSE` | Keep Lookup (non-destructive) |
| `Item_Type__c` | `Line_Type__c` | Picklist | `REUSE` | Reuse existing field |
| `Description__c` | `Description__c` | Text(255) | `REUSE` | Exact match |
| `Quantity__c` | `Quantity__c` | Number | `REUSE` | Exact match |
| `Unit_Price__c` | `Unit_Price__c` | Currency | `REUSE` | Exact match |
| `Line_Total__c` | `Line_Total__c` | Currency | `REUSE` | Retain existing field |
| `Line_Item_Code__c` | — | — | `ADD` | Optional Text(40), Uniq, ExtID |
| `Lab_Test__c` | — | — | `ADD` | Optional Lookup(`Lab_Test__c`) |
| `Lab_Order__c` | — | — | `ADD` | Optional Lookup(`Lab_Order__c`) |

## 11. `Consultation_Note__c` (0 existing records; existing object retained)

| Existing Field | Type | Action | Notes |
| :--- | :--- | :---: | :--- |
| `Appointment__c` | Lookup(`Appointment__c`) | `REUSE` | Links clinical note to visit |
| `Diagnosis__c` | Text(255) | `REUSE` | Structured diagnosis |
| `Clinical_Notes__c` | Long Text(32768) | `REUSE` | Replaces `Appointment__c.Consultation_Notes__c` |
| `Follow_up_Required__c` | Checkbox, Req | `REUSE` | Follow-up flag |
| `Follow_up_In_Days__c` | Number | `REUSE` | Follow-up interval |
