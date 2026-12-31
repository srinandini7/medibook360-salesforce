# MediBook 360 — Database Design

**Total Custom Objects:** 12  
**Total Custom Fields:** 119 *(excluding standard `Id`, `Name`, and audit fields)*  
**Total Relationships:** 26 (25 Lookup, 1 Master-Detail)

> Every custom object includes standard Salesforce audit fields: `Id`, `Name`, `OwnerId` (except Master-Detail child `Invoice_Line_Item__c`, which inherits ownership from `Invoice__c`), `CreatedById`, `CreatedDate`, `LastModifiedById`, `LastModifiedDate`, `SystemModstamp`, and `IsDeleted`.

## Object Catalog Summary

| # | Object API Name | Label | Purpose | External ID Field | Custom Fields |
| :---: | :--- | :--- | :--- | :--- | :---: |
| 1 | `Hospital__c` | Hospital | Master record for each hospital facility (Skillwallet: 3). | `Hospital_Code__c` | 10 |
| 2 | `Department__c` | Department | Clinical/operational department within a hospital (Skillwallet: 12). | `Department_Code__c` | 8 |
| 3 | `Doctor__c` | Doctor | Physician master record, uniquely identified by Medical Registration Number (Skillwallet: 20). | `Medical_Registration_Number__c` | 12 |
| 4 | `Hospital_Doctor__c` | Hospital Doctor | Junction object supporting multi-hospital doctor assignments (N:M). | `Hospital_Doctor_Code__c` | 7 |
| 5 | `Doctor_Schedule__c` | Doctor Schedule | Doctor availability window / slot template at a hospital (Skillwallet: 80). | `Schedule_Code__c` | 11 |
| 6 | `Patient__c` | Patient | Protected patient demographic and clinical-profile record. | `Patient_Code__c` | 14 |
| 7 | `Appointment__c` | Appointment | Scheduled patient visit linked to doctor, hospital, and optional schedule slot. | `Appointment_Code__c` | 12 |
| 8 | `Lab_Test__c` | Lab Test | Master catalog of diagnostic tests and standard pricing (Skillwallet: 25*). | `Test_Code__c` | 7 |
| 9 | `Test_Order__c` | Test Order | Lab test ordered during a patient appointment, with result summary. | `Order_Code__c` | 9 |
| 10 | `Invoice__c` | Invoice | Billing header for a patient and optional appointment. | `Invoice_Number__c` | 11 |
| 11 | `Invoice_Line_Item__c` | Invoice Line Item | Itemized consultation, lab test, or procedure charge on an invoice. | `Line_Item_Code__c` | 9 |
| 12 | `Payment__c` | Payment | Payment transaction against an invoice (supports partial & multiple payments). | `Payment_Reference__c` | 9 |
| | **Total** | | **12 Custom Objects** | **12 External IDs** | **119** |

*\*Confirm exact Lab Test count against full Skillwallet assignment document.*

## Key Design Decisions

### 1. Why `Hospital_Doctor__c` Is Included
A doctor can practice across more than one hospital or department. Using `Hospital_Doctor__c` eliminates duplicating `Doctor__c` records while keeping `Medical_Registration_Number__c` globally unique across the org. `Doctor__c.Primary_Department__c` remains available for quick reference and simple reporting.

### 2. Data Retention & Delete Safety
- All clinical (`Patient__c`, `Appointment__c`, `Test_Order__c`) and billing (`Invoice__c`, `Payment__c`) relationships use **Lookup** with **Restrict** delete behavior where required.
- Master-Detail is used **only** for `Invoice_Line_Item__c.Invoice__c` because line items have no meaning outside their parent invoice and benefit from roll-up aggregation (`Subtotal_Amount__c` = `SUM(Line_Total__c)`). Deleting an `Invoice__c` itself is blocked by permissions/validation once issued or paid.

### 3. Conflict Prevention & Capacity Tracking
- `Doctor_Schedule__c` defines `Schedule_Date__c`, `Start_Time__c`, `End_Time__c`, `Max_Appointments__c`, and `Booked_Count__c`.
- Validation rule: `End_Time__c > Start_Time__c`, `Max_Appointments__c >= 1`, `Booked_Count__c <= Max_Appointments__c`.
- Apex `AppointmentService` checks overlapping doctor appointments and schedule capacity before inserting or rescheduling.

### 4. Billing Integrity & Multiple Payments
- `Invoice__c` maintains `Subtotal_Amount__c`, `Tax_Amount__c`, `Total_Amount__c`, `Paid_Amount__c`, and `Status__c`.
- One `Invoice__c` can have zero, one, or many `Payment__c` records (partial payments, split tender, refunds).
- `Payment__c.Amount__c > 0` is enforced by validation rule; `Status__c` transitions to `Partially Paid` or `Paid` automatically via Flow/Apex when completed payments are recorded.

### 5. Avoiding Redundancy
- `Invoice_Line_Item__c.Line_Total__c` is a formula field (`Quantity__c * Unit_Price__c`) — never manually stored.
- `Test_Order__c.Price_At_Order__c` intentionally snapshots `Lab_Test__c.Standard_Price__c` at order time so future price changes do not corrupt historical billing.
- No redundant copy of doctor name, hospital address, or patient DOB is duplicated onto child objects; formula fields or SOQL traversal are used when needed.

## Validation Rule Summary (Planned)

| Object | Rule Name | Condition (Error When True) | Message |
| :--- | :--- | :--- | :--- |
| `Hospital__c` | `Valid_Bed_Capacity` | `Bed_Capacity__c < 0` | Bed capacity cannot be negative. |
| `Doctor__c` | `Non_Negative_Fee` | `Consultation_Fee__c < 0` | Consultation fee cannot be negative. |
| `Doctor_Schedule__c` | `Valid_Schedule_Times` | `End_Time__c <= Start_Time__c` | End time must be after start time. |
| `Doctor_Schedule__c` | `Capacity_Not_Exceeded` | `Booked_Count__c > Max_Appointments__c` | Booked count cannot exceed max appointments. |
| `Doctor_Schedule__c` | `Positive_Slot_Duration` | `Slot_Duration_Minutes__c <= 0` | Slot duration must be greater than zero. |
| `Patient__c` | `DOB_Not_In_Future` | `Date_Of_Birth__c > TODAY()` | Date of birth cannot be in the future. |
| `Appointment__c` | `Valid_Appt_Times` | `AND(NOT(ISBLANK(Appointment_End_Time__c)), Appointment_End_Time__c <= Appointment_Start_Time__c)` | Appointment end time must be after start time. |
| `Lab_Test__c` | `Non_Negative_Price` | `Standard_Price__c < 0` | Standard price cannot be negative. |
| `Test_Order__c` | `Non_Negative_Order_Price` | `Price_At_Order__c < 0` | Price at order cannot be negative. |
| `Invoice__c` | `Valid_Due_Date` | `Due_Date__c < Invoice_Date__c` | Due date cannot be before invoice date. |
| `Invoice__c` | `Prevent_Paid_Invoice_Delete` | *Handled via Apex trigger/Flow before-delete or Permission Set (no delete)* | Issued or paid invoices cannot be deleted. |
| `Invoice_Line_Item__c` | `Positive_Quantity` | `Quantity__c <= 0` | Quantity must be greater than zero. |
| `Payment__c` | `Positive_Payment_Amount` | `Amount__c <= 0` | Payment amount must be greater than zero. |
