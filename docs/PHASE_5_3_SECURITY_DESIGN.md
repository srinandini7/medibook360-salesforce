# MediBook 360 — Phase 5.3 Security Design

- Standard Salesforce OAuth authentication required; zero hardcoded credentials or tokens.
- `LabResultResource` (`global with sharing`) and `LabResultService` (`public with sharing`).
- Explicit CRUD/FLS check (`hasRequiredPermissions()`) validates `Lab_Order__c` accessibility/updateability and all 4 target fields (`Result_Value__c`, `Reference_Range__c`, `Result_Received_At__c`, `Status__c`) **before** querying or updating. Missing permission returns **HTTP 403** rather than silently stripping fields.
- Query uses `MediBookSelectors.getLabOrdersByExternalRef` (`WITH USER_MODE`, static bind variable).
- DML uses `Database.update(toUpdate, false, AccessLevel.USER_MODE)`.
- Zero patient PII (no names, MRNs, or Contact fields) selected, logged, or returned.
- Recommended future integration permission set: grant API Enabled, Apex Class access to `LabResultResource`, and Read/Edit on `Lab_Order__c` + the 5 fields above only.
