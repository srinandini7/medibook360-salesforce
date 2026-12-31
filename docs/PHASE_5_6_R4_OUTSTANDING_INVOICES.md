# Phase 5.6 — R4 Outstanding Invoices by Age

- **API Name:** `MediBook_Operations/R4_Outstanding_Invoices_by_Age`
- **Format:** Summary (grouped by `Status__c`)
- **Filters:** `Status__c NOT IN (Paid, Cancelled)` AND `Balance_Due__c > 0`
- **Aging Buckets (`0–7`, `8–30`, `Over 30` days overdue):** Use `Due_Date__c` vs `TODAY()` in a Lightning Report Row-Level Formula or Bucket Column (not added as a production schema field without approval).
