# MediBook 360 — Flow Automation Architecture

> **Status:** Design Only. No Flows have been created or activated in Phase 2.

## 1. Planned Flows Inventory

| # | Flow API Name | Type | Object / Trigger | Purpose |
| :---: | :--- | :--- | :--- | :--- |
| 1 | `MB_Patient_Registration_SF` | Screen Flow | Launched from Action / Home | Guided patient registration with duplicate-check feedback. |
| 2 | `MB_Appointment_Booking_SF` | Screen Flow | Launched from Patient / Home | Alternative declarative booking wizard using available schedules. |
| 3 | `MB_Schedule_Availability_RTF` | Record-Triggered (Before/After Save) | `Doctor_Schedule__c` Create/Update | Validate shift times and auto-toggle `Status__c` between `Available` and `Full` when `Booked_Count__c` reaches `Max_Appointments__c`. |
| 4 | `MB_Appointment_Status_RTF` | Record-Triggered (After Save) | `Appointment__c` Create/Update | Keep linked `Doctor_Schedule__c.Booked_Count__c` synchronized when status transitions to `Cancelled` / `No-Show` (or defer to `AppointmentService` if Apex handles booking). |
| 5 | `MB_Test_Order_Processing_RTF` | Record-Triggered (Before/After Save) | `Test_Order__c` Create/Update | Default `Price_At_Order__c` from `Lab_Test__c.Standard_Price__c` if blank; notify ordering doctor when `Status__c = 'Completed'`. |
| 6 | `MB_Invoice_Generation_RTF` | Record-Triggered (After Save) | `Appointment__c` Update (`Completed`) | Optionally auto-create a `Draft` `Invoice__c` with consultation line item (confirm business rule before enabling). |
| 7 | `MB_Payment_Status_Sync_RTF` | Record-Triggered (After Save) | `Payment__c` Create/Update | Recalculate `Invoice__c.Paid_Amount__c` from `Completed` payments and update `Invoice__c.Status__c` (`Partially Paid` / `Paid`). |

> **Single-Automation-Per-Concern Rule:** Do **not** run both Apex triggers and Record-Triggered Flows performing the *same* counter update on `Booked_Count__c` or `Paid_Amount__c`. During Phase 3 implementation, choose **one** owner (Apex Service recommended for high-concurrency locking, Flow for simple status updates).

## 2. Appointment Booking Workflow Diagram

```mermaid
flowchart TD
    START(["Receptionist / User Starts Booking"])
    FIND["Search or Register Patient__c"]
    SELECT["Select Hospital__c, Department__c, Doctor__c"]
    SLOT["Query Available Doctor_Schedule__c (Status = Available)"]
    AVAIL{"Slot Has Capacity & No Conflict?"}
    ERR["Show Conflict / Slot Full Message"]
    CREATE["Create Appointment__c (Status = Scheduled)"]
    INC["Increment Doctor_Schedule__c.Booked_Count__c"]
    FULL{"Booked_Count == Max_Appointments?"}
    MARKFULL["Set Schedule Status__c = Full"]
    DONE(["Confirm Booking & Return Reference Code"])

    START --> FIND --> SELECT --> SLOT --> AVAIL
    AVAIL -- "No" --> ERR --> SLOT
    AVAIL -- "Yes" --> CREATE --> INC --> FULL
    FULL -- "Yes" --> MARKFULL --> DONE
    FULL -- "No" --> DONE
```

## 3. Billing & Payment Workflow Diagram

```mermaid
flowchart TD
    VISIT(["Appointment__c Completed"])
    ORDERS["Review Completed Test_Order__c Records"]
    INV["Create Invoice__c (Status = Draft)"]
    LINES["Add Invoice_Line_Item__c (Consultation + Lab Tests)"]
    CALC["Calculate Subtotal_Amount__c, Tax_Amount__c, Total_Amount__c"]
    ISSUE["Issue Invoice__c (Status = Issued)"]
    PAY["Record Payment__c (Cash / Card / UPI / Bank / Insurance)"]
    PAYOK{"Payment Status = Completed?"}
    FAIL["Mark Failed / Notify Billing Staff"]
    SUM["Aggregate Completed Payments into Invoice__c.Paid_Amount__c"]
    CHECK{"Paid_Amount >= Total_Amount?"}
    PART["Set Invoice Status = Partially Paid"]
    PAID["Set Invoice Status = Paid"]

    VISIT --> ORDERS --> INV --> LINES --> CALC --> ISSUE --> PAY --> PAYOK
    PAYOK -- "No" --> FAIL
    PAYOK -- "Yes" --> SUM --> CHECK
    CHECK -- "No" --> PART --> PAY
    CHECK -- "Yes" --> PAID
```

## 4. Entry Criteria, Decisions & Failure Handling Summary

| Flow | Entry Criteria | Fault Path / Failure Handling |
| :--- | :--- | :--- |
| `MB_Patient_Registration_SF` | User invokes action; required inputs populated. | Display friendly Screen error; log fault; do not commit partial data. |
| `MB_Appointment_Booking_SF` | Active patient & future `Schedule_Date__c`. | Fault connector displays slot/conflict error and loops back to slot picker. |
| `MB_Schedule_Availability_RTF` | `Booked_Count__c` or `Max_Appointments__c` changed. | `End_Time__c <= Start_Time__c` rejected via Custom Error / Validation Rule. |
| `MB_Appointment_Status_RTF` | `ISNEW()` or `ISCHANGED(Status__c)`. | Fault path creates platform error log record (optional future object) or surfaces Custom Error. |
| `MB_Test_Order_Processing_RTF` | `ISNEW()` or `ISCHANGED(Status__c)`. | If `Lab_Test__c` inactive, block via Custom Error. |
| `MB_Invoice_Generation_RTF` | `Status__c` changed to `Completed` AND no existing non-void invoice for appointment. | Fault path leaves appointment `Completed` and alerts Billing Staff queue. |
| `MB_Payment_Status_Sync_RTF` | `ISNEW()` or `ISCHANGED(Status__c)` or `ISCHANGED(Amount__c)`. | Reject overpayment (`Paid_Amount__c > Total_Amount__c`) via Custom Error unless credit/refund workflow is approved. |
