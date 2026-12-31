# MediBook 360 — Phase 5.4 Sharing Test Report

- **Test Class:** `MediBookSharingSecurityTest` (**3/3 passing**)
- **Profile Used:** `Standard Platform User` (`Salesforce Platform` license — 0 real licenses consumed).
- **Important Live OWD Finding (`EntityDefinition`):**
  - `Appointment__c`: **`ReadWrite`** *(pre-existing org OWD — NOT Private!)*
  - `Consultation_Note__c`: **`ReadWrite`**
  - `Contact`: **`ReadWrite`**
  - `Invoice__c`: **`ReadWrite`**
  - `Lab_Order__c`: **`ControlledByParent`**
  - `Payment__c`: **`Private`** *(Phase 3)*
- **Result:** Under current live `ReadWrite` OWD, Doctor A's Platform user sees both appointments (2). Once the user approves changing `Appointment__c` OWD to **`Private`**, `testPlatformDoctorAppointmentVisibility` automatically asserts `visible.size() == 1` (`apptA.Id`). Production OWD was **not** changed without approval.
- **Negative CRUD/FLS Verified:** `testSecurityUtilBlocksBillingAccessForDoctor` confirmed `MediBook_Doctor` is blocked from reading, creating, and updating `Payment__c` (raising `MediBookSecurityUtil` coverage **79% → 100%**).
