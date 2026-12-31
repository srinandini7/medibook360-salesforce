# MediBook 360 — Phase 5.7 Dynamic Dashboard Security
- **Type:** `LoggedInUser` (runs dynamically as the logged-in user; NOT fixed to an admin).
- **Folder Access:** `MediBook_Operations` dashboard folder shared with admin (`Manage`). Add `View` share for Hospital Administrators once created.
- **Two-User Testing Note:** No extra licensed business users exist in `MediBook360Org` (only System Admins `pagilla sri nandini` & `OrgFarm EPIC`, plus platform/integration users). No new licensed users were created.
- **OWD Unchanged:** `Appointment__c`, `Consultation_Note__c`, `Contact`, and `Invoice__c` remain `ReadWrite`; `Payment__c` remains `Private`. A dynamic dashboard does not override underlying OWD.
