# MediBook 360 — Phase 11.2 Wave 5D: Security Risk Register

**Date:** 2026-12-31

---

| Risk ID | Risk Description | Severity | Impact | Mitigation | Owner | Status |
|---|---|---|---|---|---|---|
| **RSK-01** | `0` real `GroupMember`s & `0` `PermissionSetAssignment`s | **Medium** | Live multi-user UI isolation not yet observed | Execute onboarding checklist & UAT plan | SF Admin | Open |
| **RSK-02** | `0 / 20` `Doctor__c.User__c` mappings | **Medium** | Doctor users cannot log in to view assigned appts | Map real named clinician accounts | SF Admin | Open |
| **RSK-03** | Admin/integration-owned records do not auto-share under Option 1 | **Medium** | Hospital staff may miss Admin-created records | Transfer ownership to group members or upgrade to Option 2 (`Hospital_Code_Key__c`) | Security Architect | Open |
| **RSK-04** | `Contact` & `Payment__c` have no direct `Hospital__c` Lookup | **Medium** | Cross-hospital ownership edge cases possible | Enforce single-hospital ownership or add Option 2 helper keys | Data Architect | Open |
| **RSK-05** | Multi-transaction concurrent booking/sharing races untested externally | **Low** | Edge-case race only observable under parallel load | Run parallel REST test in sandbox before high-volume launch | QA Lead | Open |
| **RSK-06** | `Doctor__c` remains `ReadWrite` | **Low** | Staff contact fields/schedule edits broader than minimal | Revisit after finalizing schedule-edit policy | Security Architect | Open |
| **RSK-07** | DE licence cap (`6` Platform + `2` SF free) | **Info** | Cannot license all 20 synthetic doctors | Use cohorts for UAT; full licensing in production org | Program Lead | Open |
