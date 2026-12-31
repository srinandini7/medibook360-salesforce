# MediBook 360 — Apex Architecture

> **Status:** Design Only. No Apex classes or triggers have been created in Phase 2.

## 1. Layered Apex Pattern

```text
LWC / Flow
   │
   ▼
Controller Layer (@AuraEnabled, thin, DTO mapping, AuraHandledException)
   │
   ▼
Service Layer (business logic, validation, savepoints, bulk orchestration)
   │
   ▼
Selector Layer (centralized SOQL, explicit field lists, WITH USER_MODE)
   │
   ▼
Salesforce Database (12 Custom Objects)
```

## 2. Service Layer Specification

| Service Class | Primary Responsibilities | Key Bulk Operations |
| :--- | :--- | :--- |
| `HospitalService` | Hospital validation, activation/deactivation checks. | Bulk validate active status before department/schedule creation. |
| `DepartmentService` | Department-to-hospital validation, head doctor checks. | Bulk verify hospital active status; prevent duplicate dept codes. |
| `DoctorService` | Doctor onboarding, `Medical_Registration_Number__c` validation, multi-hospital assignment helper (`Hospital_Doctor__c`). | Bulk validate uniqueness and primary department alignment. |
| `DoctorScheduleService` | Schedule overlap detection, slot capacity recalculation (`Booked_Count__c`, `Status__c`). | Bulk detect overlapping shifts per `(Doctor__c, Schedule_Date__c)`. |
| `PatientService` | Patient registration, duplicate screening hook, safe profile updates. | Bulk sanitize phone/email and enforce required demographics. |
| `AppointmentService` | Booking, rescheduling, cancellation, conflict prevention, schedule count sync. | Bulk check overlapping appointments for doctors and patients; atomic `Booked_Count__c` updates. |
| `LabTestService` | Catalog lookup, test-order creation with `Price_At_Order__c` snapshot, order status updates. | Bulk snapshot `Lab_Test__c.Standard_Price__c` into `Test_Order__c.Price_At_Order__c`. |
| `BillingService` | Invoice generation from appointments/orders, tax & total calculation, void handling. | Bulk generate `Invoice__c` + `Invoice_Line_Item__c` records inside a single savepoint. |
| `PaymentService` | Record payment, prevent overpayment, recalculate `Invoice__c.Paid_Amount__c` and `Status__c`. | Bulk aggregate completed payments per `Invoice__c` and update status (`Partially Paid` / `Paid`). |

## 3. Supporting Classes

- **Controllers (Thin `@AuraEnabled` Wrappers):** `HospitalController`, `DoctorController`, `ScheduleController`, `PatientController`, `AppointmentController`, `LabTestController`, `BillingController`, `PaymentController`, `DashboardController`.
- **Selectors:** One selector per major object (e.g., `AppointmentSelector`, `DoctorScheduleSelector`, `InvoiceSelector`, `PaymentSelector`) encapsulating reusable `WITH USER_MODE` queries.
- **Exception Handling:** Custom `MediBookException extends Exception`; controllers catch domain exceptions and throw structured `AuraHandledException` with user-safe messages (never exposing stack traces or internal IDs).
- **Trigger Framework:** Lightweight one-trigger-per-object handler pattern (only for objects that genuinely require Apex triggers, such as `Appointment__c`, `Doctor_Schedule__c`, and `Payment__c`) with static recursion guards.

## 4. Transaction Boundaries & Bulkification Rules

1. **Zero SOQL or DML inside loops.** Collect record IDs into `Set<Id>`, query once into `Map<Id, SObject>`, process in memory, perform one bulk DML per object.
2. **Savepoint / Rollback:** Multi-object writes (e.g., booking an appointment + incrementing `Booked_Count__c`; generating an invoice + line items) wrap execution in `Database.setSavepoint()` and roll back on failure.
3. **Locking for Race Conditions:** Use `FOR UPDATE` when updating `Doctor_Schedule__c.Booked_Count__c` or `Invoice__c.Paid_Amount__c` to prevent double-booking or lost payment updates under concurrency.
4. **Governor Limit Budget:** Design bulk entry points to safely handle `200`-record DML batches (matching Data Loader and trigger chunk sizes).

## 5. Unit Test Strategy (For Phase 3+)

- Target **>= 85% code coverage** (exceeding Salesforce's 75% deployment minimum) across every class and trigger.
- Use a shared `@TestSetup` / `MediBookTestDataFactory` helper with unique External IDs.
- Cover: positive path, negative/validation errors, conflict/double-booking prevention, partial/multiple payments, bulk `200`-record operations, and persona security checks using `System.runAs()`.
