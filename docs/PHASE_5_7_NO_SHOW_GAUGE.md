# Component 2 — No-Show Rate Gauge
- **Type:** Gauge (`0`–`100`, target **`< 8%`**; breakpoints **`8.0`** / **`15.0`**, Low teal, Mid amber, High red).
- **Source:** `R2_No_Show_Rate_by_Department` (`Status__c != Cancelled`).
- **Honest Note:** Uses `autoselectColumnsFromReport: true` and `showPercentage: false` for Metadata API deployment; attach the native Summary Formula % column in Lightning Report Builder once transactional records exist.
