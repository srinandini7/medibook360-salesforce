# MediBook 360 — Phase 11.2 Doctor-Level Record Isolation Design

1. **Set Internal OWD to `Private`** on `Appointment__c`, `Consultation_Note__c`, `Contact`, and `Invoice__c` (and `Public Read Only` on `Hospital__c`, `Doctor__c`, `Lab_Test__c`). `Lab_Order__c` and `Invoice_Line__c` automatically inherit `Private` via `ControlledByParent`.
2. **Role Hierarchy:** Create `MediBook_Hospital_Admin` at top, with sibling branches `MediBook_Clinical_Doctors`, `MediBook_Reception`, and `MediBook_Billing` (no cross-branch visibility).
3. **User-to-Doctor Mapping Prerequisite:** Existing field `Doctor__c.User__c` is currently populated on **`0 / 20`** doctors. No records should be invented — populate `User__c` only when real licensed users exist.
4. **Apex Managed Sharing (`Appointment__Share` & `Consultation_Note__Share`):** In `AppointmentTriggerHandler` (`after insert, after update`), create `Edit` share rows (`RowCause = Manual` or custom Apex Sharing Reason) for `Doctor__r.User__c` when non-null; remove stale shares if `Doctor__c` changes.
5. **Criteria Sharing Rules:** Share `Appointment__c` & `Contact` with Receptionists public group; share `Invoice__c` & `Payment__c` with Billing Staff public group.
