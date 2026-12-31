# MediBook 360 — Phase 5.6 Report Security Audit

- **Folder Access:** `MediBook_Operations` shared with admin user (`Manage`). Grant `View` to Hospital Administrators Public Group/Role once created. Folder access does **not** bypass object/record sharing.
- **OWD Unchanged:** `Appointment__c`, `Consultation_Note__c`, `Contact`, and `Invoice__c` remain `ReadWrite` (pre-existing); `Payment__c` remains `Private`.
- **FLS Unchanged:** Pending fields (`Appointment_Code__c`, `Invoice_Number__c`, `Line_Item_Code__c`, `Payment__c.Status__c`) remain unmodified.
- **Patient Privacy:** No patient names, MRNs, or clinical notes included as default report columns.
