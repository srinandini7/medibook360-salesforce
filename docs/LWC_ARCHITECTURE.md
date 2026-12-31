# MediBook 360 — Lightning Web Component Architecture

> **Status:** Design Only. No LWCs have been created in Phase 2.  
> **Runtime:** Salesforce Lightning Experience (`MediBook_360` Lightning App).

## 1. Component Inventory & Hierarchy (13 Components)

```mermaid
flowchart TD
    DASH["medibookDashboard (App Home)"]
    HOSP["hospitalManagement"]
    DEPT["departmentManagement"]
    DOC["doctorManagement"]
    SCH["doctorScheduleManager"]
    PATREG["patientRegistration"]
    PATSRCH["patientSearch"]
    PATVIEW["patientRecordViewer"]
    APPT["appointmentBooking"]
    CAL["appointmentCalendar"]
    LAB["labTestManager"]
    BILL["billingManager"]
    PAY["paymentManager"]

    DASH --> HOSP
    DASH --> DEPT
    DASH --> DOC
    DASH --> SCH
    DASH --> PATSRCH
    DASH --> APPT
    DASH --> LAB
    DASH --> BILL
    PATSRCH --> PATREG
    PATSRCH --> PATVIEW
    APPT --> CAL
    PATVIEW --> LAB
    BILL --> PAY
```

| # | Component Name | Placement | Purpose | Primary Apex Controller |
| :---: | :--- | :--- | :--- | :--- |
| 1 | `medibookDashboard` | App Home Page | KPI summary cards, quick actions, navigation launcher. | `DashboardController` |
| 2 | `hospitalManagement` | App Tab / Modal | View/manage hospitals and active status. | `HospitalController` |
| 3 | `departmentManagement` | App Tab / Sub-view | View/manage departments per hospital. | `HospitalController` |
| 4 | `doctorManagement` | App Tab | Search/filter doctors, view registration number & hospital assignments. | `DoctorController` |
| 5 | `doctorScheduleManager` | App Tab / Doctor Record | Create/edit schedules, view capacity & slot status. | `ScheduleController` |
| 6 | `patientRegistration` | Modal / Quick Action | Guided intake form with inline duplicate warning banner. | `PatientController` |
| 7 | `patientSearch` | App Tab / Utility | Fast debounced search by Name, Phone, Email, or `Patient_Code__c`. | `PatientController` |
| 8 | `appointmentBooking` | App Tab / Patient Record | Multi-step booking: patient -> hospital/dept -> doctor -> available slot -> confirm. | `AppointmentController` |
| 9 | `appointmentCalendar` | Sub-component / Tab | Day/week grid view of doctor schedules and booked appointments. | `AppointmentController` |
| 10 | `labTestManager` | App Tab / Appointment Record | Browse lab catalog, create `Test_Order__c`, update status/results. | `LabTestController` |
| 11 | `billingManager` | App Tab / Patient Record | Generate/review `Invoice__c` and `Invoice_Line_Item__c` records. | `BillingController` |
| 12 | `paymentManager` | Sub-component / Invoice Record | Record cash/card/UPI/insurance payments and display live balance due. | `PaymentController` |
| 13 | `patientRecordViewer` | Patient Record Page | Read-only longitudinal summary (visits, test orders, invoices) respecting FLS. | `PatientController` |

## 2. Parent-Child Communication Pattern

- **Parent -> Child:** Reactive `@api` properties (e.g., `patientId`, `hospitalId`, `invoiceId`, `selectedDate`).
- **Child -> Parent:** Standard `CustomEvent` with minimal typed `detail` payload (e.g., `patientselected`, `slotbooked`, `paymentrecorded`, `refreshrequested`).
- **Sibling / Cross-Region:** Lightning Message Service (LMS) channel (`MediBookContext__c`) only where unrelated FlexiPage regions must stay synchronized (e.g., refreshing `billingManager` after `paymentManager` posts a payment).

## 3. Data Integration & UX Standards

- **Read Operations:** `@wire` adapters to cacheable (`@AuraEnabled(cacheable=true)`) Apex methods, refreshed with `refreshApex()`.
- **Write Operations:** Imperative Apex calls inside `try / catch` with explicit button disablement to prevent double-submission.
- **Loading States:** `lightning-spinner` scoped to the card/region during async calls.
- **Error States:** Centralized JS error-normalization helper converting `AuraHandledException` and LDS errors into user-friendly `ShowToastEvent` notifications and inline error banners.
- **Security Compliance:** Components rely on Salesforce FLS (`WITH USER_MODE` in Apex / UI API) to omit restricted fields automatically; UI checks (`hasPermission`) are strictly for cleaner UX, never the security boundary.
