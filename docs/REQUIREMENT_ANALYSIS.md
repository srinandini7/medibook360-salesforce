# MediBook 360 — Requirement Analysis

**Phase:** Phase 2 — Enterprise Architecture & Database Design (Design Only)  
**Source Inputs:** Phase 1 documentation (`PROJECT_OVERVIEW.md`, `ENVIRONMENT_SETUP.md`, `TECHNOLOGY_STACK.md`, `PHASE_TRACKER.md`, `ARCHITECTURE_OVERVIEW.md`, `PHASE_1_COMPLETION_REPORT.md`) and visible Skillwallet assignment requirements.

## 1. Confirmed Skillwallet Requirements

Only the following requirements are confirmed from the visible assignment scope. No additional mandatory acceptance criteria have been invented.

| ID | Category | Requirement | Design Artifact |
| :--- | :--- | :--- | :--- |
| SW-01 | Data Volume | **3** Hospitals | `Hospital__c` |
| SW-02 | Data Volume | **12** Departments | `Department__c` |
| SW-03 | Data Volume | **20** Doctors | `Doctor__c` |
| SW-04 | Data Volume | **80** Doctor Schedules | `Doctor_Schedule__c` |
| SW-05 | Data Volume | **25** Lab Tests *(pending confirmation from complete assignment text)* | `Lab_Test__c` |
| SW-06 | Data Import | Support **Data Loader** and **Data Import Wizard** | `DATA_MIGRATION_ARCHITECTURE.md` |
| SW-07 | Data Import | Support **Upsert** operations using **External IDs** | `EXTERNAL_ID_STRATEGY.md` |
| SW-08 | Data Import | **Parent linking by External ID** during CSV import | `EXTERNAL_ID_STRATEGY.md` |
| SW-09 | Data Import | **Doctor linking using Medical Registration Number** (`Medical_Registration_Number__c`) when importing schedules | `EXTERNAL_ID_STRATEGY.md` |
| SW-10 | Data Quality | **Matching Rules** and **Duplicate Rules** | `DATA_MIGRATION_ARCHITECTURE.md` |

## 2. Proposed Application Functionality

Beyond the confirmed Skillwallet data/import requirements, the MediBook 360 application design covers end-to-end hospital operations:

- Multi-hospital, department, and doctor roster management (including multi-hospital doctor assignments via `Hospital_Doctor__c`).
- Doctor schedule slot management with capacity and conflict tracking.
- Patient registration, search, and longitudinal record viewing.
- Appointment booking, status lifecycle management, and scheduling conflict prevention.
- Diagnostic lab test catalog, order creation linked to appointments, and result tracking.
- Invoice generation, itemized line items, and multi-payment tracking per invoice.
- Role-based access control for Hospital Administrator, Receptionist, Doctor, and Billing Staff.
- Lightning Experience dashboards, reports, and custom LWC workspaces.

## 3. Technical Design Decisions

| Decision | Choice | Rationale |
| :--- | :--- | :--- |
| Platform & API | Salesforce Platform, API `68.0` | Matches connected org `MediBook360Org` and `sfdx-project.json`. |
| UI Framework | Lightning Web Components (LWC) in Lightning Experience | Modern, performant, standard Salesforce UI layer. |
| Server Logic | Layered Apex (Controllers -> Services -> Selectors) | Enforces bulkification, testability, separation of concerns, and security. |
| Automation | Screen Flows & Record-Triggered Flows | Declarative automation for guided booking, status sync, and billing totals. |
| Data Retention | Lookup (`Restrict` delete) for clinical & billing records | Prevents accidental cascade deletion of patient, appointment, lab, or payment history. |
| Line-Item Relation | Master-Detail (`Invoice_Line_Item__c` -> `Invoice__c`) | Line items have no independent lifecycle outside an invoice; enables roll-up aggregation. |
| Multi-Hospital Doctors | Junction object `Hospital_Doctor__c` | Models N:M Hospital ↔ Doctor cleanly without duplicating `Doctor__c` records. |
| Doctor External Key | `Medical_Registration_Number__c` (Text, Unique CI, External ID) | Directly satisfies Skillwallet schedule import linking requirement. |

## 4. Unresolved Requirements & Gaps (Missing Assignment Criteria)

The full Skillwallet assignment document was not attached in Phase 1 or Phase 2. The following items require confirmation before Phase 3 implementation:

1. **Lab Test Count Confirmation:** Confirm whether **25** `Lab_Test__c` records is the exact mandatory count.
2. **Additional Mandatory Objects / Fields:** Confirm whether Skillwallet specifies exact API names, field labels, or picklist values beyond those proposed here.
3. **Patient & Appointment Sample Counts:** Confirm whether specific counts of `Patient__c`, `Appointment__c`, `Test_Order__c`, `Invoice__c`, or `Payment__c` records are required for submission.
4. **Duplicate & Matching Rules Scope:** Confirm which exact objects/fields must have active Matching Rules and Duplicate Rules (e.g., `Patient__c` Email/Phone/DOB, `Doctor__c` Medical Registration Number/Email, `Hospital__c` Name/City).
5. **Required Reports / Dashboards / Emails:** Confirm whether specific named reports, dashboards, or email alerts are graded.
6. **Tax / Discount / Currency Rules:** Confirm currency (INR vs USD), GST/tax calculation rules, and refund handling policies.
7. **Org Deployment Order & Demo Users:** Confirm whether dedicated demo user accounts/licenses are available in `MediBook360Org` for role-based testing (Developer Edition orgs have limited Salesforce user licenses).
