# Phase 5.6 — R1 Appointments by Hospital, Department & Status

- **API Name:** `MediBook_Operations/R1_Appointments_by_Hospital_Dept_Status`
- **Format:** Summary | **Chart:** `VerticalColumnStacked` (`Hospital_Name__c` × `Status__c`)
- **Date Filter:** `Appointment__c.Start__c` = `INTERVAL_THISMONTH`
- **Groupings:** `Hospital_Name__c`, `Department__c`, `Status__c`
- **Note:** Label shortened to `R1 - Appointments by Hosp Dept Status` to satisfy Salesforce's 40-char Report Name limit.
