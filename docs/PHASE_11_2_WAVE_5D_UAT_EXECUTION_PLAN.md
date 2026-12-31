# MediBook 360 — Phase 11.2 Wave 5D: Real-User UAT Execution Plan

**Date:** 2026-12-31  
**Status:** **PREPARED — NO USERS CREATED**

---

| # | Persona | Licence | PermSet | Public Group | Doctor Mapping | Expected Access | Expected Denial | Evidence to Capture |
|---|---|---|---|---|---|---|---|---|
| 1 | Hospital Admin | Salesforce | `MediBook_Hospital_Administrator` | None | None | Full catalog CRUD, `viewAll` transactional, `R` notes | Cannot edit `Consultation_Note__c` | Screenshot + SOQL |
| 2 | H1 Receptionist | SF Platform | `MediBook_Receptionist` | `MediBook_H1_Reception` | None | `R/C/E` H1 `Appointment__c` & `Contact` | H2/H3 appts, `Consultation_Note__c`, billing | `UserRecordAccess` + UI |
| 3 | H2 Receptionist | SF Platform | `MediBook_Receptionist` | `MediBook_H2_Reception` | None | `R/C/E` H2 `Appointment__c` & `Contact` | H1/H3 appts, notes, billing | `UserRecordAccess` + UI |
| 4 | H3 Receptionist | SF Platform | `MediBook_Receptionist` | `MediBook_H3_Reception` | None | `R/C/E` H3 `Appointment__c` & `Contact` | H1/H2 appts, notes, billing | `UserRecordAccess` + UI |
| 5 | H1 Billing | SF Platform | `MediBook_Billing_Staff` | `MediBook_H1_Billing` | None | `R` H1 appt/contact; `R/E` H1 `Invoice__c`/`Invoice_Line__c`/`Payment__c` | H2/H3 finance, notes, `Allergies__c`, schedules | `UserRecordAccess` + UI |
| 6 | H2 Billing | SF Platform | `MediBook_Billing_Staff` | `MediBook_H2_Billing` | None | Same for H2 | H1/H3 finance, notes, `Allergies__c`, schedules | `UserRecordAccess` + UI |
| 7 | H3 Billing | SF Platform | `MediBook_Billing_Staff` | `MediBook_H3_Billing` | None | Same for H3 | H1/H2 finance, notes, `Allergies__c`, schedules | `UserRecordAccess` + UI |
| 8 | Doctor A (H1/H2) | SF Platform | `MediBook_Doctor` | None | Map to `MED-1001` | `Edit` assigned `Appointment__c` & `Consultation_Note__c` | Doctor B records, billing | `UserRecordAccess` + UI |
| 9 | Doctor B (H2/H3) | SF Platform | `MediBook_Doctor` | None | Map to `MED-1003` | `Edit` assigned `Appointment__c` & `Consultation_Note__c` | Doctor A records, billing | `UserRecordAccess` + UI |

*(Note: Developer Edition org has **`6` Platform + `2` SF** free licences — execute UAT in 2 cohorts or deactivate/reuse test slots cleanly after sign-off.)*
