# MediBook 360 — Phase 11.2 FLS & CRUD Audit

**Live `FieldPermissions` Verified:** All 6 fields below currently have **`0`** rows in `MediBook_*` Permission Sets:

| Field | Affected Components | Recommended Grant |
| :--- | :--- | :--- |
| `Appointment__c.Appointment_Code__c` | Data Loader / Future REST | Admin: R/E; Receptionist: R |
| `Appointment__c.Hospital__c` | `AppointmentBookingFlowAction`, Reports | Admin/Receptionist: R/E; Doctor/Billing: R |
| `Appointment__c.Department__c` | `AppointmentBookingFlowAction`, Reports | Admin/Receptionist: R/E; Doctor/Billing: R |
| `Invoice__c.Invoice_Number__c` | Data Loader / Billing | Admin/Billing: R/E |
| `Invoice_Line__c.Line_Item_Code__c` | Data Loader / Billing | Admin/Billing: R/E |
| `Payment__c.Status__c` | `TestDataFactory`, Billing | Admin/Billing: R/E |

**Why `AppointmentBookingFlowAction` Matters:** Currently it skips `Hospital__c`/`Department__c` when `!isCreateable()` so booking works without bypassing `USER_MODE`. Granting R/E to Admin/Receptionist enables automatic population with zero Apex changes.
