# Phase 10 — Security Audit
- **Live OWD (Unchanged):** `Appointment__c` (`ReadWrite`), `Consultation_Note__c` (`ReadWrite`), `Contact` (`ReadWrite`), `Invoice__c` (`ReadWrite`), `Lab_Order__c` (`ControlledByParent`), `Payment__c` (`Private`).
- **Risk-Ranked Issues:**
  - **HIGH (`SEC-01`):** `Appointment__c`, `Consultation_Note__c`, `Contact`, and `Invoice__c` have `ReadWrite` OWD — strict doctor-level appointment isolation is **NOT** enforced at the platform layer yet.
  - **MEDIUM (`SEC-02`):** Pending FLS on `Appointment_Code__c`, `Invoice_Number__c`, `Line_Item_Code__c`, and `Payment__c.Status__c`.
  - **LOW (`SEC-03`):** `MediBook_Operations` report/dashboard folders shared only with admin (`Manage`) until Hospital Administrator group/users exist.
- **Positive:** Zero secrets, zero hardcoded IDs, `with sharing` + `WITH USER_MODE` + `AccessLevel.USER_MODE` across production Apex, `MediBookSecurityUtil` **100%** covered.
