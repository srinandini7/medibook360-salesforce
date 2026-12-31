# Component 5 — Average Lab Turnaround Hours
- **Type:** Metric (`Average(Appointment__c.Lab_Orders__r$Actual_Turnaround_Hours__c)`).
- **Source:** `D2_Average_Lab_Turnaround_Hours` (`Appointments_with_Lab_Orders__c`, `Status__c = Result Ready`, `Actual_Turnaround_Hours__c >= 0`).
- **Existing Formula Reused:** `IF(ISBLANK(Result_Received_At__c), NULL, (Result_Received_At__c - CreatedDate) * 24)`. Zero schema changes needed.
