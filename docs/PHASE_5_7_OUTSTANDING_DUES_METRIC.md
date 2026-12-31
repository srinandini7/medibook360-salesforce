# Component 6 — Outstanding Dues
- **Type:** Metric (`Sum(Invoice__c.Balance_Due__c)`).
- **Source:** `R4_Outstanding_Invoices_by_Age` (`Status__c NOT IN (Paid, Cancelled)`, `Balance_Due__c > 0`).
- Uses org currency; breakpoints `10,000` / `50,000`.
