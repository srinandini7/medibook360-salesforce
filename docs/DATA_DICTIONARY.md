# MediBook 360 — Data Dictionary

**Custom Objects:** 12  
**Custom Fields:** 119  
**Standard Audit Fields on Every Object:** `Id`, `Name`, `OwnerId` *(inherited on Master-Detail child `Invoice_Line_Item__c`)*, `CreatedById`, `CreatedDate`, `LastModifiedById`, `LastModifiedDate`, `SystemModstamp`, `IsDeleted`.

*Legend: `Req` = Required, `Opt` = Optional, `CI` = Case-Insensitive.*

---

## 1. `Hospital__c` (Label: Hospital) — 10 Custom Fields

| Field API Name | Label | Type | Req/Opt | Unique | External ID | Default | Relationship / Validation |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Hospital_Code__c` | Hospital Code | Text(20) | Req | Yes (CI) | Yes | — | Primary upsert key |
| `Address__c` | Address | Text Area(255) | Opt | No | No | — | — |
| `City__c` | City | Text(80) | Req | No | No | — | — |
| `State__c` | State | Text(80) | Opt | No | No | — | — |
| `Postal_Code__c` | Postal Code | Text(20) | Opt | No | No | — | — |
| `Phone__c` | Phone | Phone | Req | No | No | — | — |
| `Email__c` | Email | Email | Opt | No | No | — | Valid email format |
| `Hospital_Type__c` | Hospital Type | Picklist | Opt | No | No | `Multi-Specialty` | `Multi-Specialty`, `Specialty`, `Clinic`, `Diagnostic Center` |
| `Bed_Capacity__c` | Bed Capacity | Number(6,0) | Opt | No | No | — | Validation: `>= 0` |
| `Is_Active__c` | Is Active | Checkbox | Opt | No | No | `true` | — |

---

## 2. `Department__c` (Label: Department) — 8 Custom Fields

| Field API Name | Label | Type | Req/Opt | Unique | External ID | Default | Relationship / Validation |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Department_Code__c` | Department Code | Text(30) | Req | Yes (CI) | Yes | — | Primary upsert key |
| `Hospital__c` | Hospital | Lookup(`Hospital__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Specialty__c` | Specialty | Text(100) | Opt | No | No | — | — |
| `Description__c` | Description | Long Text Area(1000) | Opt | No | No | — | — |
| `Floor_Number__c` | Floor Number | Text(20) | Opt | No | No | — | — |
| `Extension_Number__c` | Extension Number | Text(20) | Opt | No | No | — | — |
| `Head_Of_Department__c` | Head Of Department | Lookup(`Doctor__c`) | Opt | No | No | — | Delete Constraint: Clear value |
| `Is_Active__c` | Is Active | Checkbox | Opt | No | No | `true` | — |

---

## 3. `Doctor__c` (Label: Doctor) — 12 Custom Fields

| Field API Name | Label | Type | Req/Opt | Unique | External ID | Default | Relationship / Validation |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Medical_Registration_Number__c` | Medical Registration Number | Text(40) | Req | Yes (CI) | Yes | — | Skillwallet schedule-linking key |
| `First_Name__c` | First Name | Text(60) | Req | No | No | — | — |
| `Last_Name__c` | Last Name | Text(60) | Req | No | No | — | — |
| `Email__c` | Email | Email | Req | Yes (CI) | No | — | Valid email format |
| `Phone__c` | Phone | Phone | Req | No | No | — | — |
| `Specialization__c` | Specialization | Picklist | Req | No | No | — | `Cardiology`, `Neurology`, `Orthopedics`, `Pediatrics`, `General Medicine`, `Dermatology`, `Oncology`, `Radiology`, `Pathology`, `Emergency Medicine`, `ENT`, `Gynecology` |
| `Primary_Department__c` | Primary Department | Lookup(`Department__c`) | Opt | No | No | — | Delete Constraint: Restrict |
| `Qualification__c` | Qualification | Text(120) | Opt | No | No | — | — |
| `Years_of_Experience__c` | Years of Experience | Number(2,0) | Opt | No | No | — | — |
| `Consultation_Fee__c` | Consultation Fee | Currency(10,2) | Req | No | No | `0.00` | Validation: `>= 0` |
| `Status__c` | Status | Picklist | Opt | No | No | `Active` | `Active`, `On Leave`, `Inactive` |
| `Is_Active__c` | Is Active | Checkbox | Opt | No | No | `true` | — |

---

## 4. `Hospital_Doctor__c` (Label: Hospital Doctor) — 7 Custom Fields

| Field API Name | Label | Type | Req/Opt | Unique | External ID | Default | Relationship / Validation |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Hospital_Doctor_Code__c` | Hospital Doctor Code | Text(40) | Req | Yes (CI) | Yes | — | Primary upsert key |
| `Hospital__c` | Hospital | Lookup(`Hospital__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Doctor__c` | Doctor | Lookup(`Doctor__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Department__c` | Department | Lookup(`Department__c`) | Opt | No | No | — | Delete Constraint: Clear value |
| `Role__c` | Role | Picklist | Opt | No | No | `Attending` | `Attending`, `Visiting`, `Consultant`, `Department Head` |
| `Start_Date__c` | Start Date | Date | Opt | No | No | — | — |
| `Is_Active__c` | Is Active | Checkbox | Opt | No | No | `true` | — |

---

## 5. `Doctor_Schedule__c` (Label: Doctor Schedule) — 11 Custom Fields

| Field API Name | Label | Type | Req/Opt | Unique | External ID | Default | Relationship / Validation |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Schedule_Code__c` | Schedule Code | Text(40) | Req | Yes (CI) | Yes | — | Primary upsert key |
| `Doctor__c` | Doctor | Lookup(`Doctor__c`) | Req | No | No | — | Restrict delete; linked via `Doctor__r.Medical_Registration_Number__c` |
| `Hospital__c` | Hospital | Lookup(`Hospital__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Department__c` | Department | Lookup(`Department__c`) | Opt | No | No | — | Delete Constraint: Clear value |
| `Schedule_Date__c` | Schedule Date | Date | Req | No | No | — | — |
| `Start_Time__c` | Start Time | Time | Req | No | No | — | — |
| `End_Time__c` | End Time | Time | Req | No | No | — | Validation: `> Start_Time__c` |
| `Slot_Duration_Minutes__c` | Slot Duration (Minutes) | Number(3,0) | Req | No | No | `30` | Validation: `> 0` |
| `Max_Appointments__c` | Max Appointments | Number(3,0) | Req | No | No | `1` | Validation: `>= 1` |
| `Booked_Count__c` | Booked Count | Number(3,0) | Opt | No | No | `0` | Validation: `<= Max_Appointments__c` |
| `Status__c` | Status | Picklist | Opt | No | No | `Available` | `Available`, `Full`, `Blocked`, `Cancelled` |

---

## 6. `Patient__c` (Label: Patient) — 14 Custom Fields

| Field API Name | Label | Type | Req/Opt | Unique | External ID | Default | Relationship / Validation |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Patient_Code__c` | Patient Code | Text(30) | Req | Yes (CI) | Yes | — | Primary upsert key |
| `First_Name__c` | First Name | Text(60) | Req | No | No | — | — |
| `Last_Name__c` | Last Name | Text(60) | Req | No | No | — | — |
| `Date_Of_Birth__c` | Date Of Birth | Date | Req | No | No | — | Validation: `<= TODAY()` |
| `Gender__c` | Gender | Picklist | Opt | No | No | — | `Male`, `Female`, `Non-Binary`, `Prefer Not to Say` |
| `Email__c` | Email | Email | Opt | No | No | — | Used in Matching Rule |
| `Phone__c` | Phone | Phone | Req | No | No | — | Used in Matching Rule |
| `Address__c` | Address | Text Area(255) | Opt | No | No | — | — |
| `Blood_Group__c` | Blood Group | Picklist | Opt | No | No | — | `A+`, `A-`, `B+`, `B-`, `AB+`, `AB-`, `O+`, `O-`, `Unknown` |
| `Emergency_Contact_Name__c` | Emergency Contact Name | Text(120) | Opt | No | No | — | — |
| `Emergency_Contact_Phone__c` | Emergency Contact Phone | Phone | Opt | No | No | — | — |
| `Allergies__c` | Allergies | Long Text Area(1000) | Opt | No | No | — | Restricted FLS |
| `Insurance_Provider__c` | Insurance Provider | Text(100) | Opt | No | No | — | — |
| `Insurance_Policy_Number__c` | Insurance Policy Number | Text(60) | Opt | No | No | — | Restricted FLS |

---

## 7. `Appointment__c` (Label: Appointment) — 12 Custom Fields

| Field API Name | Label | Type | Req/Opt | Unique | External ID | Default | Relationship / Validation |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Appointment_Code__c` | Appointment Code | Text(40) | Req | Yes (CI) | Yes | — | Primary upsert key |
| `Patient__c` | Patient | Lookup(`Patient__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Doctor__c` | Doctor | Lookup(`Doctor__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Doctor_Schedule__c` | Doctor Schedule | Lookup(`Doctor_Schedule__c`) | Opt | No | No | — | Delete Constraint: Restrict |
| `Hospital__c` | Hospital | Lookup(`Hospital__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Department__c` | Department | Lookup(`Department__c`) | Opt | No | No | — | Delete Constraint: Clear value |
| `Appointment_Date__c` | Appointment Date | Date | Req | No | No | — | — |
| `Appointment_Start_Time__c` | Appointment Start Time | Time | Req | No | No | — | — |
| `Appointment_End_Time__c` | Appointment End Time | Time | Opt | No | No | — | Validation: `> Appointment_Start_Time__c` |
| `Status__c` | Status | Picklist | Opt | No | No | `Scheduled` | `Scheduled`, `Confirmed`, `Checked-In`, `Completed`, `Cancelled`, `No-Show` |
| `Reason_For_Visit__c` | Reason For Visit | Text Area(255) | Opt | No | No | — | — |
| `Consultation_Notes__c` | Consultation Notes | Long Text Area(2000) | Opt | No | No | — | Restricted FLS (clinical) |

---

## 8. `Lab_Test__c` (Label: Lab Test) — 7 Custom Fields

| Field API Name | Label | Type | Req/Opt | Unique | External ID | Default | Relationship / Validation |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Test_Code__c` | Test Code | Text(30) | Req | Yes (CI) | Yes | — | Primary upsert key |
| `Category__c` | Category | Picklist | Req | No | No | — | `Hematology`, `Biochemistry`, `Microbiology`, `Radiology`, `Pathology`, `Cardiology`, `Immunology`, `Urinalysis`, `Other` |
| `Description__c` | Description | Long Text Area(1000) | Opt | No | No | — | — |
| `Standard_Price__c` | Standard Price | Currency(10,2) | Req | No | No | `0.00` | Validation: `>= 0` |
| `Turnaround_Time_Hours__c` | Turnaround Time (Hours) | Number(4,0) | Opt | No | No | — | — |
| `Sample_Type__c` | Sample Type | Picklist | Opt | No | No | — | `Blood`, `Urine`, `Saliva`, `Tissue`, `Imaging`, `Swab`, `None` |
| `Is_Active__c` | Is Active | Checkbox | Opt | No | No | `true` | — |

---

## 9. `Test_Order__c` (Label: Test Order) — 9 Custom Fields

| Field API Name | Label | Type | Req/Opt | Unique | External ID | Default | Relationship / Validation |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Order_Code__c` | Order Code | Text(40) | Req | Yes (CI) | Yes | — | Primary upsert key |
| `Appointment__c` | Appointment | Lookup(`Appointment__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Patient__c` | Patient | Lookup(`Patient__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Lab_Test__c` | Lab Test | Lookup(`Lab_Test__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Ordered_By__c` | Ordered By | Lookup(`Doctor__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Order_Date__c` | Order Date | DateTime | Req | No | No | — | — |
| `Status__c` | Status | Picklist | Opt | No | No | `Ordered` | `Ordered`, `Sample Collected`, `In Progress`, `Completed`, `Cancelled` |
| `Result_Summary__c` | Result Summary | Long Text Area(2000) | Opt | No | No | — | Restricted FLS (clinical) |
| `Price_At_Order__c` | Price At Order | Currency(10,2) | Req | No | No | `0.00` | Validation: `>= 0` |

---

## 10. `Invoice__c` (Label: Invoice) — 11 Custom Fields

| Field API Name | Label | Type | Req/Opt | Unique | External ID | Default | Relationship / Validation |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Invoice_Number__c` | Invoice Number | Text(40) | Req | Yes (CI) | Yes | — | Primary upsert key |
| `Patient__c` | Patient | Lookup(`Patient__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Appointment__c` | Appointment | Lookup(`Appointment__c`) | Opt | No | No | — | Delete Constraint: Restrict |
| `Hospital__c` | Hospital | Lookup(`Hospital__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Invoice_Date__c` | Invoice Date | Date | Req | No | No | — | — |
| `Due_Date__c` | Due Date | Date | Req | No | No | — | Validation: `>= Invoice_Date__c` |
| `Subtotal_Amount__c` | Subtotal Amount | Currency(12,2) / Roll-Up option | Opt | No | No | `0.00` | `SUM(Invoice_Line_Item__c.Line_Total__c)` |
| `Tax_Amount__c` | Tax Amount | Currency(12,2) | Opt | No | No | `0.00` | — |
| `Total_Amount__c` | Total Amount | Currency(12,2) | Req | No | No | `0.00` | `Subtotal + Tax` |
| `Paid_Amount__c` | Paid Amount | Currency(12,2) | Opt | No | No | `0.00` | Updated from completed `Payment__c` records |
| `Status__c` | Status | Picklist | Opt | No | No | `Draft` | `Draft`, `Issued`, `Partially Paid`, `Paid`, `Overdue`, `Void` |

---

## 11. `Invoice_Line_Item__c` (Label: Invoice Line Item) — 9 Custom Fields

| Field API Name | Label | Type | Req/Opt | Unique | External ID | Default | Relationship / Validation |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Line_Item_Code__c` | Line Item Code | Text(40) | Req | Yes (CI) | Yes | — | Primary upsert key |
| `Invoice__c` | Invoice | Master-Detail(`Invoice__c`) | Req | No | No | — | Inherits ownership; enables roll-up |
| `Item_Type__c` | Item Type | Picklist | Req | No | No | — | `Consultation`, `Lab Test`, `Procedure`, `Medication`, `Other` |
| `Lab_Test__c` | Lab Test | Lookup(`Lab_Test__c`) | Opt | No | No | — | Delete Constraint: Clear value |
| `Test_Order__c` | Test Order | Lookup(`Test_Order__c`) | Opt | No | No | — | Delete Constraint: Clear value |
| `Description__c` | Description | Text(255) | Req | No | No | — | — |
| `Quantity__c` | Quantity | Number(6,2) | Req | No | No | `1` | Validation: `> 0` |
| `Unit_Price__c` | Unit Price | Currency(10,2) | Req | No | No | `0.00` | Validation: `>= 0` |
| `Line_Total__c` | Line Total | Formula(Currency, 12,2) | Opt | No | No | — | `Quantity__c * Unit_Price__c` |

---

## 12. `Payment__c` (Label: Payment) — 9 Custom Fields

| Field API Name | Label | Type | Req/Opt | Unique | External ID | Default | Relationship / Validation |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- | :--- |
| `Payment_Reference__c` | Payment Reference | Text(50) | Req | Yes (CI) | Yes | — | Primary upsert key |
| `Invoice__c` | Invoice | Lookup(`Invoice__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Patient__c` | Patient | Lookup(`Patient__c`) | Req | No | No | — | Delete Constraint: Restrict |
| `Payment_Date__c` | Payment Date | DateTime | Req | No | No | — | — |
| `Amount__c` | Amount | Currency(12,2) | Req | No | No | — | Validation: `> 0` |
| `Payment_Method__c` | Payment Method | Picklist | Req | No | No | — | `Cash`, `Card`, `UPI`, `Bank Transfer`, `Insurance` |
| `Transaction_Id__c` | Transaction Id | Text(80) | Opt | No | No | — | External gateway reference |
| `Status__c` | Status | Picklist | Opt | No | No | `Pending` | `Pending`, `Completed`, `Failed`, `Refunded` |
| `Notes__c` | Notes | Text Area(255) | Opt | No | No | — | — |

---

## Field Count Verification

| Object | Custom Fields |
| :--- | :---: |
| `Hospital__c` | 10 |
| `Department__c` | 8 |
| `Doctor__c` | 12 |
| `Hospital_Doctor__c` | 7 |
| `Doctor_Schedule__c` | 11 |
| `Patient__c` | 14 |
| `Appointment__c` | 12 |
| `Lab_Test__c` | 7 |
| `Test_Order__c` | 9 |
| `Invoice__c` | 11 |
| `Invoice_Line_Item__c` | 9 |
| `Payment__c` | 9 |
| **Total** | **119** |
