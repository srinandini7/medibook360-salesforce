# MediBook 360 — Phase 5.3 Bulk Processing Report

Verified inside Salesforce via `LabResultResourceTest.testBulk200ResultsUsesOneQueryAndOneDml`:

- **Submitted items:** **200**
- **Updated items:** **200** (`Status__c = 'Result Ready'`)
- **HTTP Status:** **200**
- **SOQL queries measured (`Limits.getQueries()` delta):** **`1`** (via `MediBookSelectors.getLabOrdersByExternalRef`)
- **DML statements measured (`Limits.getDmlStatements()` delta):** **`1`** (`Database.update(toUpdate, false, AccessLevel.USER_MODE)`)
- **Runtime:** `2254 ms`
- **Zero SOQL or DML inside loops.**
