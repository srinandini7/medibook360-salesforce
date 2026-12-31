# MediBook 360 — Security Architecture

> **Principle:** Least privilege at every layer. Hiding a field or button in an LWC is **never** treated as security. Every permission must be enforced by Salesforce OWD, Sharing Rules, Object/Field-Level Security (FLS), and server-side Apex security checks.

## 1. Organization-Wide Defaults (OWD)

| Object | Internal OWD | Rationale |
| :--- | :--- | :--- |
| `Hospital__c` | Public Read Only | Reference facility catalog needed by all staff. |
| `Department__c` | Public Read Only | Reference department catalog. |
| `Doctor__c` | Public Read Only | Provider directory for scheduling and referrals. |
| `Hospital_Doctor__c` | Public Read Only | Assignment directory for scheduling validation. |
| `Doctor_Schedule__c` | Public Read Only | Staff must view open slots to prevent conflicts. |
| `Lab_Test__c` | Public Read Only | Standard diagnostic test catalog. |
| `Patient__c` | **Private** | Contains PII and protected medical attributes (`Allergies__c`, `Insurance_Policy_Number__c`). |
| `Appointment__c` | **Private** | Links patient identity and clinical visit reasons/notes. |
| `Test_Order__c` | **Private** | Contains clinical test orders and `Result_Summary__c`. |
| `Invoice__c` | **Private** | Financial records restricted to Billing Staff and Admins. |
| `Invoice_Line_Item__c` | Controlled by Parent | Inherits sharing from Master-Detail parent `Invoice__c`. |
| `Payment__c` | **Private** | Financial payment ledger restricted to Billing Staff and Admins. |

## 2. Permission Set Architecture (Object Permissions Matrix)

*Legend: `C` = Create, `R` = Read, `E` = Edit, `D` = Delete, `VA` = View All, `MA` = Modify All, `—` = No Access.*

| Object | Hospital Administrator | Receptionist | Doctor | Billing Staff |
| :--- | :---: | :---: | :---: | :---: |
| `Hospital__c` | C, R, E, D, VA, MA | R | R | R |
| `Department__c` | C, R, E, D, VA, MA | R | R | R |
| `Doctor__c` | C, R, E, D, VA, MA | R | R | R |
| `Hospital_Doctor__c` | C, R, E, D, VA, MA | R | R | — |
| `Doctor_Schedule__c` | C, R, E, D, VA, MA | R | R, E *(own)* | — |
| `Patient__c` | C, R, E, D, VA, MA | C, R, E | R | R *(limited FLS)* |
| `Appointment__c` | C, R, E, D, VA, MA | C, R, E | R, E | R *(limited FLS)* |
| `Lab_Test__c` | C, R, E, D, VA, MA | R | R | R |
| `Test_Order__c` | C, R, E, D, VA, MA | — | C, R, E | R *(price/status only)* |
| `Invoice__c` | C, R, E, VA, MA | — | — | C, R, E, VA |
| `Invoice_Line_Item__c` | Controlled by Parent | — | — | C, R, E *(via Invoice)* |
| `Payment__c` | C, R, E, VA, MA | — | — | C, R, E, VA |

> **Delete Restriction:** Non-admin personas have **zero Delete access** on `Patient__c`, `Appointment__c`, `Test_Order__c`, `Invoice__c`, and `Payment__c`. Even administrators should not delete issued/paid invoices (use `Status__c = 'Void'` instead).

## 3. Sensitive Field-Level Security (FLS) Restrictions

| Object.Field | Hospital Admin | Receptionist | Doctor | Billing Staff |
| :--- | :---: | :---: | :---: | :---: |
| `Patient__c.Allergies__c` | R, E | — | R, E | — |
| `Patient__c.Blood_Group__c` | R, E | R | R, E | — |
| `Patient__c.Insurance_Provider__c` | R, E | R, E | — | R, E |
| `Patient__c.Insurance_Policy_Number__c` | R, E | R, E | — | R, E |
| `Appointment__c.Consultation_Notes__c` | R | — | R, E | — |
| `Test_Order__c.Result_Summary__c` | R | — | R, E | — |
| `Invoice__c.Subtotal_Amount__c / Tax / Total / Paid` | R, E | — | — | R, E |
| `Payment__c.Transaction_Id__c` | R, E | — | — | R, E |

## 4. Record Sharing Strategy

- **Criteria-Based Sharing Rules:**
  - Share active `Patient__c` and `Appointment__c` records with Receptionist public group for front-desk scheduling.
  - Share `Invoice__c` and `Payment__c` records with Billing Staff public group.
- **Apex Managed Sharing (Future Option):** Share `Patient__c`, `Appointment__c`, and `Test_Order__c` records with the assigned `Doctor__c`'s linked Salesforce `User` (requires an optional `User__c` lookup if persona-based login testing is enabled in `MediBook360Org`).
- **Role Hierarchy:** Hospital Administrator sits at the top; clinical and billing teams sit in sibling branches to prevent cross-branch over-exposure.

## 5. Apex Security Enforcement Standards

1. **Sharing Declarations:** All controllers, services, and selectors declare **`with sharing`**.
2. **SOQL Security:** Use **`WITH USER_MODE`** (preferred on API `68.0`) on all user-facing queries.
3. **DML Security:** Use `Database.insert/update(..., AccessLevel.USER_MODE)` or `Security.stripInaccessible(...)` before DML and before returning DTOs to LWCs.
4. **No SOQL Injection:** Always use bind variables (`:param`) — never concatenate raw user input into dynamic SOQL.
5. **Sensitive Data Hygiene:** Never log PII, insurance numbers, or clinical notes to `System.debug()` in production code.
