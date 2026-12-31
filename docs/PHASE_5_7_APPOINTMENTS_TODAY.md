# Component 1 — Appointments Today
- **Type:** Metric | **Source:** `D1_Appointments_Today` (`Start__c = INTERVAL_TODAY`, `Status__c != Cancelled`).
- **Thresholds:** Breakpoints `1` / `10` (Low red, Mid amber, High teal).
- Includes `Booked`, `Checked-in`, `Completed`, `No-show`; excludes `Cancelled`.
