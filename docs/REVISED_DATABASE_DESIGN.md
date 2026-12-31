# MediBook 360 — Revised Database Design (Option A)

> Supersedes the greenfield Phase 2 database design for deployment into `MediBook360Org`. The original [DATABASE_DESIGN.md](DATABASE_DESIGN.md) is preserved as the historical baseline.

## Canonical Object Architecture (Option A)

| # | Object API Name | Origin | Purpose | Existing Records |
| :---: | :--- | :--- | :--- | :---: |
| 1 | `Contact` *(Standard)* | Existing | **Canonical Patient record** (9 MediBook custom fields + `Patient_Duplicate_Alert`). | **11** |
| 2 | `Hospital__c` | Existing | Hospital facility master. | **2** |
| 3 | `Department__c` | Existing | Department within a hospital. | **4** |
| 4 | `Doctor__c` | Existing | Physician master (`Medical_Registration_Number__c`). | **5** |
| 5 | `Doctor_Schedule__c` | Existing | Recurring weekly schedule (`Day_of_Week__c`, `Schedule_External_ID__c`). | **10** |
| 6 | `Appointment__c` | Existing | Patient visit (`Patient__c` → `Contact`, `Start__c`/`End__c` DateTime). | 0 |
| 7 | `Lab_Test__c` | Existing | Diagnostic test catalog (`Test_Code__c`, `Price__c`). | **10** |
| 8 | `Lab_Order__c` | Existing | Diagnostic order linked to `Appointment__c` & `Lab_Test__c`. | 0 |
| 9 | `Invoice__c` | Existing | Billing header (`Patient__c` → `Contact`, waivers, totals). | 0 |
| 10 | `Invoice_Line__c` | Existing | Billing line items linked to `Invoice__c`. | 0 |
| 11 | `Consultation_Note__c` | Existing | Clinical diagnosis & notes linked to `Appointment__c`. | 0 |
| 12 | `Payment__c` *(Proposed New)* | **New** | Multi-payment & partial payment ledger linked to `Invoice__c` and `Contact`. | 0 |

*(Deferred / Optional: `Hospital_Doctor__c` — do **not** create unless multi-hospital doctor assignment is confirmed as a requirement.)*

## Key Architecture Benefits

- **Zero destructive changes:** All 10 existing custom objects and 42 live records are preserved intact.
- **No duplicate data models:** Zero duplicate `Patient__c`, `Test_Order__c`, or `Invoice_Line_Item__c` objects.
- **Better clinical security:** Existing `Consultation_Note__c` isolates sensitive clinical notes from front-desk `Appointment__c` access.
- **Better scheduling/calendar model:** Existing `Appointment__c.Start__c` / `End__c` (`DateTime`) and `Doctor_Schedule__c.Day_of_Week__c` + `Break_Start__c` / `Break_End__c` are ready for immediate use.
- **Multi-payment support:** Adding only `Payment__c` enables split/partial/refund tracking on top of existing `Invoice__c`.

## Revised ER Diagram (Option A)

```mermaid
erDiagram
    CONTACT ||--o{ APPOINTMENT__C : "books (Patient__c)"
    CONTACT ||--o{ INVOICE__C : "billed to (Patient__c)"
    CONTACT ||--o{ PAYMENT__C : "makes (proposed)"
    HOSPITAL__C ||--o{ DEPARTMENT__C : "contains"
    DEPARTMENT__C o|--o{ DOCTOR__C : "assigns"
    DOCTOR__C ||--o{ DOCTOR_SCHEDULE__C : "works"
    DOCTOR__C ||--o{ APPOINTMENT__C : "conducts"
    APPOINTMENT__C ||--o{ LAB_ORDER__C : "orders"
    LAB_TEST__C ||--o{ LAB_ORDER__C : "catalog item"
    APPOINTMENT__C o|--o{ CONSULTATION_NOTE__C : "documents"
    APPOINTMENT__C o|--o{ INVOICE__C : "billed via"
    INVOICE__C ||--o{ INVOICE_LINE__C : "line items"
    INVOICE__C ||--o{ PAYMENT__C : "paid via (proposed)"
```
