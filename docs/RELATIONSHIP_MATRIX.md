# MediBook 360 — Relationship Matrix

**Total Relationships:** 26 (25 Lookup, 1 Master-Detail)  
**Orphaned Relationships:** 0 (every parent and child object exists in the canonical 12-object schema).

| # | Parent Object | Child Object | Field API Name | Type | Req/Opt | Delete Behavior | Cascade-Delete & Retention Notes |
| :---: | :--- | :--- | :--- | :--- | :---: | :--- | :--- |
| 1 | `Hospital__c` | `Department__c` | `Hospital__c` | Lookup | Req | Restrict | Prevents deleting a hospital with active departments. |
| 2 | `Doctor__c` | `Department__c` | `Head_Of_Department__c` | Lookup | Opt | Clear value | Department survives if head doctor changes. |
| 3 | `Department__c` | `Doctor__c` | `Primary_Department__c` | Lookup | Opt | Restrict | Prevents deleting a department assigned as primary. |
| 4 | `Hospital__c` | `Hospital_Doctor__c` | `Hospital__c` | Lookup | Req | Restrict | Preserves hospital staffing history. |
| 5 | `Doctor__c` | `Hospital_Doctor__c` | `Doctor__c` | Lookup | Req | Restrict | Preserves doctor assignment history. |
| 6 | `Department__c` | `Hospital_Doctor__c` | `Department__c` | Lookup | Opt | Clear value | Optional department scoping for multi-hospital assignments. |
| 7 | `Doctor__c` | `Doctor_Schedule__c` | `Doctor__c` | Lookup | Req | Restrict | Linked via `Medical_Registration_Number__c` during import. |
| 8 | `Hospital__c` | `Doctor_Schedule__c` | `Hospital__c` | Lookup | Req | Restrict | Ensures every schedule belongs to a hospital facility. |
| 9 | `Department__c` | `Doctor_Schedule__c` | `Department__c` | Lookup | Opt | Clear value | Optional department context for schedule reporting. |
| 10 | `Patient__c` | `Appointment__c` | `Patient__c` | Lookup | Req | Restrict | Protects patient visit history from deletion. |
| 11 | `Doctor__c` | `Appointment__c` | `Doctor__c` | Lookup | Req | Restrict | Protects physician clinical history. |
| 12 | `Doctor_Schedule__c` | `Appointment__c` | `Doctor_Schedule__c` | Lookup | Opt | Restrict | Prevents deleting a schedule linked to booked appointments. |
| 13 | `Hospital__c` | `Appointment__c` | `Hospital__c` | Lookup | Req | Restrict | Ensures facility attribution and reporting. |
| 14 | `Department__c` | `Appointment__c` | `Department__c` | Lookup | Opt | Clear value | Optional departmental attribution. |
| 15 | `Appointment__c` | `Test_Order__c` | `Appointment__c` | Lookup | Req | Restrict | Ties diagnostic orders to originating visit. |
| 16 | `Patient__c` | `Test_Order__c` | `Patient__c` | Lookup | Req | Restrict | Enables direct patient lab history without losing records. |
| 17 | `Lab_Test__c` | `Test_Order__c` | `Lab_Test__c` | Lookup | Req | Restrict | Prevents deleting catalog tests with historical orders. |
| 18 | `Doctor__c` | `Test_Order__c` | `Ordered_By__c` | Lookup | Req | Restrict | Maintains clinical ordering audit trail. |
| 19 | `Patient__c` | `Invoice__c` | `Patient__c` | Lookup | Req | Restrict | Billing records must never cascade-delete with a patient. |
| 20 | `Appointment__c` | `Invoice__c` | `Appointment__c` | Lookup | Opt | Restrict | Supports both appointment-based and standalone invoices. |
| 21 | `Hospital__c` | `Invoice__c` | `Hospital__c` | Lookup | Req | Restrict | Required for facility-level financial reporting. |
| 22 | `Invoice__c` | `Invoice_Line_Item__c` | `Invoice__c` | Master-Detail | Req | Cascade (child only) | Line items have no lifecycle outside their invoice. Deleting `Invoice__c` is restricted via permissions/validation once issued or paid. |
| 23 | `Lab_Test__c` | `Invoice_Line_Item__c` | `Lab_Test__c` | Lookup | Opt | Clear value | Optional catalog link for lab charges. |
| 24 | `Test_Order__c` | `Invoice_Line_Item__c` | `Test_Order__c` | Lookup | Opt | Clear value | Optional traceability back to ordered lab test. |
| 25 | `Invoice__c` | `Payment__c` | `Invoice__c` | Lookup | Req | Restrict | Supports multiple payments per invoice; prevents losing payment ledger on invoice deletion. |
| 26 | `Patient__c` | `Payment__c` | `Patient__c` | Lookup | Req | Restrict | Preserves financial audit trail per patient. |

## Referential Integrity Safeguards

1. **Cross-Object Consistency (Enforced via Validation / Apex Service):**
   - When `Appointment__c.Doctor_Schedule__c` is populated, `Appointment__c.Doctor__c`, `Hospital__c`, and `Appointment_Date__c` must match the referenced `Doctor_Schedule__c`.
   - `Test_Order__c.Patient__c` must match `Test_Order__c.Appointment__r.Patient__c`.
   - `Payment__c.Patient__c` must match `Payment__c.Invoice__r.Patient__c`.
2. **Protection of Clinical & Financial Records:**
   - Zero Master-Detail relationships descend from `Patient__c`, `Doctor__c`, `Hospital__c`, or `Appointment__c`.
   - Users outside `Hospital Administrator` receive no Delete permission on clinical or billing objects.
