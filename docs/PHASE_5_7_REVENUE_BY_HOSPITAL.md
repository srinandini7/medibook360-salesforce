# Component 4 — Revenue by Hospital (Collected)
- **Type:** Donut (`Sum(Invoice__c.Amount_Paid__c)`, grouped by `Invoice__c.Hospital__c`).
- **Source:** `R6_Appointments_and_Revenue_by_Hospital` (`THIS_MONTH`).
- Clearly labeled **Collected** because it aggregates `Amount_Paid__c` (paid amount), not billed `Net_Payable__c`.
