# MediBook 360 — Option A Incremental Implementation Plan

## Objective

Extend the existing `MediBook360Org` (`00DgK00000l2sinUAA`) schema safely in small, verifiable, **100% additive / non-destructive** deployments while preserving all 42 existing records.

## Security Migration Plan (Preserving Existing Settings)

1. **Retrieve Current OWD & Sharing Settings** (read-only) before proposing any global security change.
2. **Create 4 New Permission Sets** (no existing MediBook permission sets exist — zero collisions):
   - `MediBook_Hospital_Administrator`
   - `MediBook_Receptionist`
   - `MediBook_Doctor`
   - `MediBook_Billing_Staff`
3. **Key Security Alignment with Option A:**
   - Grant Doctor access to `Consultation_Note__c` (FLS R/E) and restrict Receptionist/Billing Staff from `Consultation_Note__c` and `Contact.Allergies__c` (if added).
   - Restrict Billing Staff to `Contact` (limited FLS), `Invoice__c`, `Invoice_Line__c`, and `Payment__c`.
   - Use existing `Doctor__c.User__c` lookup for future Apex Managed Sharing to doctors.
   - Zero Delete permissions for non-admin personas on clinical or billing objects.

## Recommended Incremental Deployment Sequence

### Batch 1 — Non-Conflicting Additive Fields on Existing Objects
- Add approved optional fields to `Hospital__c`, `Department__c`, `Doctor__c`, `Doctor_Schedule__c`, `Contact`, `Appointment__c`, `Lab_Test__c`, `Lab_Order__c`, `Invoice__c`, `Invoice_Line__c`.
- Add new External IDs only where missing: `Appointment__c.Appointment_Code__c`, `Invoice__c.Invoice_Number__c`, `Invoice_Line__c.Line_Item_Code__c`.
- **Zero existing fields modified, renamed, or deleted.**

### Batch 2 — New Object: `Payment__c` (Pending Confirmation)
- Create `Payment__c` with `Payment_Reference__c` (External ID, Unique CI), `Invoice__c` (Lookup, Restrict), `Patient__c` (Lookup → `Contact`, Restrict), `Payment_Date__c`, `Amount__c`, `Payment_Method__c`, `Transaction_Id__c`, `Status__c`, `Notes__c`.
- Create custom tab `Payment__c`.

### Batch 3 — Validation Rules, Matching Rules & Duplicate Rules
- Deploy non-blocking/accurate validation rules aligned to existing field API names (`Doctor_Schedule__c.End_Time__c > Start_Time__c`, `Lab_Test__c.Price__c >= 0`, `Payment__c.Amount__c > 0`, `Invoice_Line__c.Quantity__c > 0`, etc.).
- Retrieve & inspect `Contact.Patient_Duplicate_Alert` first; add non-conflicting Matching/Duplicate rules for `Doctor__c` and `Hospital__c`.

### Batch 4 — Permission Sets & MediBook 360 Lightning Application
- Deploy the 4 Permission Sets (`MediBook_Hospital_Administrator`, `MediBook_Receptionist`, `MediBook_Doctor`, `MediBook_Billing_Staff`).
- Create the `MediBook_360` Lightning Application referencing all **existing tabs** (`Hospital__c`, `Department__c`, `Doctor__c`, `Doctor_Schedule__c`, `Appointment__c`, `Lab_Test__c`, `Lab_Order__c`, `Invoice__c`, `Invoice_Line__c`, `Consultation_Note__c`) + standard `Contact` tab + new `Payment__c` tab.

### Batch 5 — Post-Deployment Validation & Verification
- Run `sf project deploy validate` before each deploy batch with explicit `--target-org MediBook360Org`.
- Re-verify all **42 original records** remain intact and unmodified.
