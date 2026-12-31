# MediBook 360 — Post-Deployment Verification

**Date:** 2026-12-31  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`

---

## 1. Production Record Integrity (Verified Live)

| Object | Count | Status |
|---|---:|---|
| `Hospital__c` | `3` | ✅ Intact |
| `Department__c` | `12` | ✅ Intact |
| `Doctor__c` | `20` (`0/20` mapped to `User__c`) | ✅ Intact |
| `Doctor_Schedule__c` | `80` | ✅ Intact |
| `Lab_Test__c` | `10` | ✅ Intact |
| `Contact` | `11` | ✅ Intact |
| `Appointment__c` | **`4`** (`APT-000001`–`APT-000004`, all `Booked`) | ✅ Intact |

## 2. Security Baseline Verified

- 5 `Private` OWDs: `Appointment__c`, `Consultation_Note__c`, `Contact`, `Invoice__c`, `Payment__c`.
- 6 Public Groups (`DoesIncludeBosses=false`): `MediBook_H1/H2/H3_Reception`, `MediBook_H1/H2/H3_Billing`.
- 18 Wave 5B owner-based Sharing Rules active; `0` rules on `Consultation_Note__c`.
- Wave 4B/4C Doctor Managed Sharing & `SEC-AUD-01/02` fixes active and green (`44/44` pass, `92%` coverage).
- Real named-user UI UAT remains pending (`0` group members, `0` PermSet assignments, `0/20` mapped doctors).
