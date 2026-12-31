# MediBook 360 — Phase 5.3 Lab Order Field Mapping

| JSON Property | Apex Type | `Lab_Order__c` Field | Salesforce Type | Notes |
| :--- | :--- | :--- | :--- | :--- |
| `externalLabReference` | `String` | `External_Lab_Reference__c` | `Text(50)` Unique ExtID | Lookup match key (not updated) |
| `resultValue` | `String` | `Result_Value__c` | `Text(255)` | Required nonblank |
| `referenceRange` | `String` | `Reference_Range__c` | `Text(255)` | Required nonblank |
| `resultTime` | `Datetime` (ISO-8601) | `Result_Received_At__c` | `DateTime` | Parsed via `JSON.deserialize` |
| *(server-set)* | `String` | `Status__c` | `Picklist` | Set to `Result Ready` |
