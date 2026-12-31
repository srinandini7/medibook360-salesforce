# MediBook 360 — Phase 5.2 Field Mapping

| Object | Field API Name | Data Type | Usage in Phase 5.2 |
| :--- | :--- | :--- | :--- |
| `Doctor__c` | `Active__c`, `Slot_Length_in_Minutes__c` | Checkbox, Number | Active check & slot duration (default 30 min) |
| `Doctor_Schedule__c` | `Doctor__c`, `Day_of_Week__c`, `Start_Time__c`, `End_Time__c`, `Break_Start__c`, `Break_End__c` | Lookup, Picklist, Time | Recurring weekly availability windows minus breaks |
| `Appointment__c` | `Doctor__c`, `Patient__c`, `Start__c`, `End__c`, `Type__c`, `Status__c`, `Reason_for_Visit__c` | Lookup, DateTime, Picklist, LongText | Slot exclusion, overlap check, trigger validation |
| `Contact` | `MailingPostalCode`, `MailingCity`, `MailingState`, `MailingCountry`, `PIN_Lookup_Status__c` | Text, Picklist (`Success`, `Not Found`, `Failed`) | `PinCodeQueueable` target fields |
