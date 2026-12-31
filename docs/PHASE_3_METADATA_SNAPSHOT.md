# MediBook 360 — Phase 3 Metadata Snapshot Summary

**Snapshot Path:** `C:\SalesforceProjects\medibook-360\recovery-snapshot`  
**Retrieved Via:** `sf project retrieve start --target-org MediBook360Org --output-dir recovery-snapshot` (API `68.0`, Status: `Succeeded`)

## Retrieved Components

- **Custom Objects & Standard `Contact` (11):** `Hospital__c`, `Department__c`, `Doctor__c`, `Doctor_Schedule__c`, `Appointment__c`, `Lab_Test__c`, `Lab_Order__c`, `Invoice__c`, `Invoice_Line__c`, `Consultation_Note__c`, `Contact` (including all existing fields, compact layouts, list views, and `Appointment__c` RecordTypes `In_person` & `Teleconsultation`).
- **Custom Tabs (10):** One for each existing custom object above.
- **Duplicate Rule (1):** `Contact.Patient_Duplicate_Alert` (`Active`, `Allow` + `Alert` + `Report`).
- **Matching Rules (1 file):** `Contact.matchingRule-meta.xml` (`Patient_Mobile_DOB_Matching`, `Active`).

## Known Limitations

- Does not include `devedapp__*` managed package metadata.
- Does not include org-level data records or PII.
- Existing `Org-Wide Defaults` were not modified and require no snapshot restore.
