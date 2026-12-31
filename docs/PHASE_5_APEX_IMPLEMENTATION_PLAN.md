# MediBook 360 — Phase 5 Apex Implementation Plan

**Status:** Planning Only — Not Implemented.

## 1. Proposed Classes (Option A Schema Aligned)

| Sub-Phase | Class Name | Type | Responsibility |
| :--- | :--- | :--- | :--- |
| 5.1 | `MediBookException` | Utility | Typed domain exception class. |
| 5.1 | `MediBookTestDataFactory` | `@IsTest` | Reusable synthetic test data builder using External IDs (zero hardcoded IDs). |
| 5.1 | `HospitalSelector` / `DoctorSelector` / `ScheduleSelector` | Selector | `with sharing`, `WITH USER_MODE` SOQL queries. |
| 5.2 | `DoctorScheduleService` | Service | Query recurring `Day_of_Week__c` + break windows (`Break_Start__c`–`Break_End__c`) and optional `Schedule_Date__c` overrides. |
| 5.2 | `AppointmentService` | Service | Book, reschedule, cancel `Appointment__c` (`Start__c`/`End__c` DateTime); prevent overlapping doctor/patient bookings; enforce `Max_Appointments__c` when set. |
| 5.2 | `AppointmentController` | Controller | Thin `@AuraEnabled` facade for LWC booking/calendar. |
| 5.3 | `LabOrderService` | Service | Create `Lab_Order__c` from `Appointment__c` + `Lab_Test__c`; snapshot `Lab_Test__c.Price__c` into `Price_At_Order__c`; update `Appointment__c.Lab_Orders_Count__c` & `Pending_Results__c`. |
| 5.3 | `ConsultationNoteService` | Service | Create/read `Consultation_Note__c` strictly enforcing clinical CRUD/FLS. |
| 5.4 | `BillingService` | Service | Create `Invoice__c` + `Invoice_Line__c`; calculate `Subtotal__c`, `Tax_Amount__c`, `Net_Payable__c`, `Balance_Due__c` with `Waiver__c` / `Waiver_Approved__c`. |
| 5.4 | `PaymentService` | Service | Record multiple/partial `Payment__c` entries; prevent overpayment; aggregate `Completed` payments into `Invoice__c.Amount_Paid__c`, `Balance_Due__c`, `Status__c` using `FOR UPDATE` locking. |
| 5.4 | `BillingController` | Controller | Thin `@AuraEnabled` facade for billing/payment LWCs. |
| 5.1–5.4 | `*Test` classes | `@IsTest` | >= 85% coverage; positive, negative, bulk (200 recs), and `System.runAs()` security tests. |

## 2. Mandatory Coding Standards

- All classes declare **`with sharing`**.
- All queries use **`WITH USER_MODE`** and bind variables (zero SOQL injection).
- All DML uses **`AccessLevel.USER_MODE`** or **`Security.stripInaccessible()`**.
- **Zero SOQL or DML inside loops.**
- Wrap multi-object writes in `Database.setSavepoint()` / `Database.rollback()`.
- **No hardcoded Salesforce Record IDs** and **no secrets** in code.
- Choose **single owner** (Apex Service) for counter/balance aggregation (`Amount_Paid__c`, `Balance_Due__c`, `Lab_Orders_Count__c`) to avoid Flow/Trigger double-execution.
