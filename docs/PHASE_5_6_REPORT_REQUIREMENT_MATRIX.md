# MediBook 360 — Phase 5.6 Report Requirement Matrix

| ID | Requirement | API Name | Status |
| :--- | :--- | :--- | :---: |
| Folder | `MediBook Operations` | `MediBook_Operations` | **Deployed** |
| RT1 | Appointments with Lab Orders | `Appointments_with_Lab_Orders` | **Deployed** (`outerJoin: true`) |
| RT2 | Invoices with Invoice Lines | `Invoices_with_Invoice_Lines` | **Deployed** (`outerJoin: true`) |
| RT3 | Doctors with or without Appointments | `Doctors_with_or_without_Appointments` | **Deployed** (`outerJoin: true`) |
| R1 | Appointments by Hospital, Dept, Status (THIS_MONTH + Chart) | `R1_Appointments_by_Hospital_Dept_Status` | **Deployed** |
| R2 | No-show Rate by Department | `R2_No_Show_Rate_by_Department` | **Deployed** *(summary formula added in UI if desired)* |
| R3 | Doctor Utilisation Matrix | `R3_Doctor_Utilisation_by_Weekday` | **Deployed** *(Day granularity; weekday name formula optional)* |
| R4 | Outstanding Invoices by Age | `R4_Outstanding_Invoices_by_Age` | **Deployed** *(0–7/8–30/30+ bucket configured in UI)* |
| R5 | Doctors Without Appointments This Week (Cross Filter) | `R5_Doctors_Without_Appointments_This_Week` | **Deployed** |
| R6 | Appointments & Revenue by Hospital (Joined) | `R6_Appointments_and_Revenue_by_Hospital` | **Deployed** *(Summary base; see R6 doc for Joined block note)* |
| Sub | R4 Monday 9:00 AM email to Billing Officer | — | **Pending** (no Billing Officer user exists) |
