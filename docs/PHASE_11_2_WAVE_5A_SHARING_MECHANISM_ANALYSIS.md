# MediBook 360 — Phase 11.2 Wave 5A: Sharing Mechanism Analysis

**Date:** 2026-12-31  
**Status:** **DESIGN ONLY — NO LIVE CHANGES**

---

| Mechanism | Appropriate For | Security Implications | Limitations | Hospital Isolation? | Conflicts with Wave 4B? |
|---|---|---|---|---|---|
| **Public Groups (6 hospital-scoped groups)** | `MediBook_H1/H2/H3_Reception`, `MediBook_H1/H2/H3_Billing` | Clean least-privilege grouping; zero hierarchy leakage | Manual membership maintenance when staff transfer | **Yes** | **No** |
| **Criteria-Based Sharing Rules** | `Appointment__c`, `Invoice__c` *(requires stored text `Hospital_Code_Key__c`)* | Native declarative sharing, zero Apex DML | Cannot filter on Lookup IDs or cross-object formulas directly | **Yes** (with text key) | **No** (separate from `Assigned_Doctor__c`) |
| **Owner-Based Sharing Rules** | `Contact`, `Payment__c` (within a single hospital team) | Simple, zero schema additions | Only works if every creator belongs to one hospital group (fails for multi-hospital staff) | **Partial** | **No** |
| **Role Hierarchy** | Executive / Hospital Admin upward visibility **only** | Upward roll-up bypasses `Private` OWD | Never place Doctor below Reception/Billing! | Yes (parallel branches) | Risk only if misconfigured |
| **Apex Managed Sharing** | `Payment__c` (via `Invoice__r.Hospital__r.Hospital_Code__c`) if strict hospital isolation needed | Handles cross-object parent resolution (`Payment → Invoice → Hospital`) cleanly | Requires custom Sharing Reason + trigger + batch recalc | **Yes** | **No** (distinct `RowCause`) |
| **`ControlledByParent`** | `Invoice_Line__c`, `Lab_Order__c`, `Department__c`, `Doctor_Schedule__c` | Zero extra rules; auto-inherits parent | Cannot differ from parent | Follows parent | **No** |

**Recommended Wave 5B Approach:**
1. Create **6 hospital-scoped Public Groups** (`MediBook_H1_Reception`, `MediBook_H2_Reception`, `MediBook_H3_Reception`, `MediBook_H1_Billing`, `MediBook_H2_Billing`, `MediBook_H3_Billing`).
2. Add **owner-based Sharing Rules** on `Appointment__c`, `Contact`, `Invoice__c`, and `Payment__c` *within each hospital group* (Wave 5B Option 1 — **zero new fields, zero new Apex**) — **OR** add `Hospital_Code_Key__c` before-save Flows + criteria-based sharing rules (Wave 5B Option 2 — handles cross-hospital record creation by Admins/integrations!).
