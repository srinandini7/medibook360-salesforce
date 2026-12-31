# MediBook 360 — System Architecture

**Target Platform:** Salesforce Lightning Experience (`MediBook360Org`, API `68.0`)  
**Pattern:** Layered Enterprise Salesforce Architecture

## 1. High-Level System Architecture Diagram

```mermaid
flowchart TB
    subgraph Users["User Personas"]
        ADMIN["Hospital Administrator"]
        RECEP["Receptionist"]
        DOC["Doctor"]
        BILL["Billing Staff"]
    end

    subgraph Presentation["Presentation Layer — Lightning Experience"]
        APP["MediBook 360 Lightning App"]
        LWC["Custom Lightning Web Components (13 Components)"]
        STD["Standard Record Pages / FlexiPages"]
        RPT["Reports & Dashboards"]
    end

    subgraph Automation["Automation Layer"]
        SF["Screen Flows"]
        RTF["Record-Triggered Flows"]
    end

    subgraph Application["Application Layer — Apex"]
        CTRL["Apex Controllers (@AuraEnabled)"]
        SVC["Apex Service Layer (9 Services)"]
        SEL["Apex Selector / Data Access Layer"]
        DOM["Validation / Conflict / Exception Utilities"]
    end

    subgraph Data["Data Layer — Salesforce Platform"]
        OBJ["12 Custom Objects (119 Custom Fields)"]
        DUP["Matching Rules & Duplicate Rules"]
        VR["Validation Rules"]
    end

    subgraph Integration["Data Migration & Integration"]
        DL["Data Loader / Data Import Wizard"]
        CSV["CSV Templates (External ID Upsert)"]
    end

    subgraph Security["Cross-Cutting Security Layer"]
        OWD["Private / Controlled OWD & Sharing Rules"]
        PS["Permission Sets & FLS"]
        ES["WITH USER_MODE / stripInaccessible"]
    end

    Users --> APP
    APP --> LWC
    APP --> STD
    APP --> RPT
    LWC --> CTRL
    LWC --> SF
    CTRL --> SVC
    SF --> SVC
    SVC --> SEL
    SVC --> DOM
    SEL --> OBJ
    RTF --> OBJ
    OBJ --> DUP
    OBJ --> VR
    CSV --> DL
    DL --> OBJ
    Security -.-> Presentation
    Security -.-> Application
    Security -.-> Data
```

## 2. Layer Responsibilities & Interactions

| Layer | Components | Primary Responsibility | Rules / Boundaries |
| :--- | :--- | :--- | :--- |
| **Presentation** | MediBook 360 Lightning App, 13 LWCs, FlexiPages, Reports & Dashboards | User interaction, responsive UI, loading/error states, navigation | No SOQL/DML logic; never relies solely on UI hiding for security. |
| **Automation** | Screen Flows, Record-Triggered Flows | Guided multi-step processes, status propagation, lightweight declarative updates | Bulk-safe; avoid conflicting with Apex triggers on the same object. |
| **Apex Controllers** | `@AuraEnabled` controllers | Thin entry point for LWCs; input validation, DTO mapping, structured error responses | No business rules or raw SOQL inside controllers. |
| **Apex Service Layer** | `HospitalService`, `DepartmentService`, `DoctorService`, `DoctorScheduleService`, `PatientService`, `AppointmentService`, `LabTestService`, `BillingService`, `PaymentService` | Core business rules, conflict prevention, transaction boundaries, savepoint/rollback | Bulkified; always enforces CRUD/FLS and sharing (`with sharing`). |
| **Apex Selector Layer** | Per-object selector classes | Centralized, reusable SOQL queries with explicit field lists and `WITH USER_MODE` | No DML; never uses `SELECT *`; protects against SOQL injection. |
| **Data Layer** | 12 Custom Objects, Validation Rules, Matching & Duplicate Rules | Persistent storage, referential integrity, External ID uniqueness | Protects clinical and financial history from unintended cascade deletion. |
| **Data Migration** | CSV templates, Data Loader, Data Import Wizard | Controlled initial and repeat upsert imports linked via External IDs | Strict parent-before-child sequence; audited error logs. |
| **Security (Cross-Cutting)** | OWD, Permission Sets, Sharing Rules, FLS, Apex security checks | Least-privilege access across all personas | Server-side enforcement required at both platform and Apex layers. |

## 3. MediBook 360 Lightning Application

- **App Name:** MediBook 360 (`MediBook_360`)
- **Navigation Tabs (Planned):**
  - Home (`medibookDashboard`)
  - Hospitals (`Hospital__c`)
  - Departments (`Department__c`)
  - Doctors (`Doctor__c`)
  - Schedules (`Doctor_Schedule__c`)
  - Patients (`Patient__c`)
  - Appointments (`Appointment__c`)
  - Lab Tests (`Lab_Test__c`)
  - Test Orders (`Test_Order__c`)
  - Invoices (`Invoice__c`)
  - Payments (`Payment__c`)
  - Reports & Dashboards

## 4. Reports & Dashboards (Design Scope)

- **Executive / Admin Dashboard:** Hospitals, active doctors, daily appointment volume, utilization by department.
- **Scheduling Dashboard:** Available vs. full vs. cancelled slots, no-show rate.
- **Clinical / Lab Dashboard:** Pending vs. completed test orders, turnaround time by category.
- **Billing Dashboard:** Revenue invoiced vs. collected, outstanding balances, payment method breakdown.
