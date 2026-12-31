# MediBook 360 — Phase 5.7 Dashboard Requirement Matrix
| # | Component | Type | Source Report | Status |
| :---: | :--- | :--- | :--- | :---: |
| 1 | Appointments Today | Metric | `D1_Appointments_Today` | **Deployed** |
| 2 | No-Show Rate (Target < 8%) | Gauge | `R2_No_Show_Rate_by_Department` | **Deployed** *(UI summary formula pending)* |
| 3 | Appointments by Department | Bar | `R1_Appointments_by_Hospital_Dept_Status` | **Deployed** |
| 4 | Revenue by Hospital (Collected) | Donut | `R6_Appointments_and_Revenue_by_Hospital` | **Deployed** (`Sum(Amount_Paid__c)`) |
| 5 | Average Lab Turnaround Hours | Metric | `D2_Average_Lab_Turnaround_Hours` | **Deployed** (`Avg(Actual_Turnaround_Hours__c)`) |
| 6 | Outstanding Dues | Metric | `R4_Outstanding_Invoices_by_Age` | **Deployed** (`Sum(Balance_Due__c)`) |
| 7 | Appointments per Day | Line | `D3_Appointments_per_Day` | **Deployed** |
