# Practice Defect 02 RCA — `PinCodeQueueable` State & Country Picklist Failure

*(Independent historical MediBook 360 dry-run defect — **NOT** a trainer Bug Pack defect.)*

- **Defect ID:** `DEF-P58-02`
- **Environment:** `MediBook360Org` Dry-Run Deploy **`0AfgK00000gPUHFSA4`** (Phase 5.2)
- **Symptom:** `PinCodeQueueableTest.testPinSuccess` failed with `System.AssertException: Expected: Success, Actual: null`.
- **Expected Behavior:** Updating `Contact` with `MailingCity='Bengaluru'`, `MailingState='Karnataka'`, and `PIN_Lookup_Status__c='Success'` persists all 3 fields.
- **Actual Behavior:** Partial-success `Database.update(updates, false, AccessLevel.USER_MODE)` silently rejected the row, leaving `PIN_Lookup_Status__c` as `null`.
- **Reproduction Steps:** Execute `PinCodeQueueable` with mocked 200 JSON containing `District: "Bengaluru", State: "Karnataka"` without populating `MailingCountry`.
- **Evidence:** Deploy ID `0AfgK00000gPUHFSA4` (9/10 passing; `testPinSuccess` line 39 failed) + `sobject describe Contact` confirming `MailingStateCode` and `MailingCountryCode` are enabled.
- **Order-of-Execution Stage:** System Validation / Save stage (State & Country Picklist integrity check during `Database.update`).
- **Root Cause:** State & Country Picklists are enabled on `Contact` in `MediBook360Org`, so setting `MailingState='Karnataka'` without `MailingCountry='India'` fails Salesforce field integrity validation.
- **Corrective Change:** Set `upd.MailingCountry = 'India'` whenever `MailingState` is populated by the India Postal PIN parser.
- **Regression Test:** `PinCodeQueueableTest.testPinSuccess` and 3 companion mock tests (4/4 passing in Run `707gK00001IFXPR`; `PinCodeQueueable` **89%** coverage).
- **Prevention Strategy:** Always inspect `sobject describe` for `*StateCode`/`*CountryCode` picklists when writing address integrations and test with real org validation enabled.
