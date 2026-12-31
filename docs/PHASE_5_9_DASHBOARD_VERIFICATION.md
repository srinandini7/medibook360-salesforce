# MediBook 360 — Phase 5.9 Dashboard Verification
- **Dashboard:** `MediBook Operations Command Centre` (`01ZgK00000A0j0zUAB`, Folder `MediBook_Operations`, Type: **`LoggedInUser`**).
- **Components (7):** Appointments Today (Metric), No-Show Rate (Gauge `<8%`), Average Lab Turnaround Hours (Metric), Outstanding Dues (Metric), Appointments by Department (Bar), Revenue by Hospital Collected (Donut), Appointments per Day (Line).
- **Limits:** **3 / 3** Developer Edition dynamic dashboards used.
- **Filter Note:** `Hospital` filter mapped on all 7 components; `Department` filter omitted (`Invoice__c` has no direct `Department__c` field).
- **Empty Data & Two-User Note:** Transactional counts = `0`; no extra licensed business users exist.
