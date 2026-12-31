# MediBook 360 — Relationship Validation Report

**Date:** 2026-12-31  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`

---

## 1. Live Parent-Child Integrity Checks

| Relationship | Orphaned Live Records | Status |
|---|---:|---|
| `Hospital__c` → `Department__c` (`Department__c.Hospital__c = NULL`) | **`0`** | ✅ Clean (`12/12` linked) |
| `Department__c` → `Doctor__c` (`Doctor__c.Department__c = NULL`) | **`0`** | ✅ Clean (`20/20` linked) |
| `Doctor__c` → `Doctor_Schedule__c` (`Doctor_Schedule__c.Doctor__c = NULL`) | **`0`** | ✅ Clean (`80/80` linked) |
| `Account` → `Contact` (`Contact.AccountId != NULL`) | `1 / 11` linked | ℹ️ `10` Account-less Contacts (valid under `Private` `Contact` OWD) |
| `Appointment__c` → `Contact` / `Doctor__c` / `Hospital__c` / `Department__c` | N/A (`0` live rows) | Awaiting `Appointments.csv` |

## 2. Hospital Association Findings (`Contact` & `Payment__c`)

- **`Invoice__c`:** Has direct `Hospital__c` Lookup.
- **`Appointment__c`:** Has optional `Hospital__c` and `Department__c` Lookups.
- **`Contact`:** Has **NO `Hospital__c` Lookup** (hospital association exists only indirectly via future `Appointment__c` / `Invoice__c` records).
- **`Payment__c`:** Has **NO `Hospital__c` Lookup** (hospital association derives indirectly via `Payment__c.Invoice__r.Hospital__c`).
