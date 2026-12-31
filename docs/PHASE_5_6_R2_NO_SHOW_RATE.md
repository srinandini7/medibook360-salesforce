# Phase 5.6 — R2 No-Show Rate by Department

- **API Name:** `MediBook_Operations/R2_No_Show_Rate_by_Department`
- **Format:** Summary (grouped by `Department__c`, `Status__c`)
- **Filter:** `Status__c != Cancelled` (excludes Cancelled from denominator)
- **Rate Definition:** `No-show appointments / Eligible (non-Cancelled) appointments × 100`. Add a Summary Formula column in Lightning Report Builder once transactional data exists to empirically validate division-by-zero behavior.
