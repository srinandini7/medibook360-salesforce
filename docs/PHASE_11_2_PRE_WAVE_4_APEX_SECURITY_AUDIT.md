# MediBook 360 — Phase 11.2 Pre-Wave 4: Apex Security Audit

**Date:** 2026-12-30  
**Scope:** All production Apex classes & triggers in `force-app/main/default/classes/` and `triggers/`.

---

## 1. Sharing & Security Matrix

| Class / Trigger | Sharing Keyword | Query / DML Mode | Dynamic SOQL? | Patient PII Exposed? | Assessment |
|---|---|---|---|---|---|
| `AppointmentBookingService` | `with sharing` | System SOQL (no `USER_MODE`) | No | No | **⚠️ HIGH (`SEC-AUD-01`)** — see below |
| `SlotService` | `with sharing` | `WITH USER_MODE` | No | No (`Start__c`/`End__c` only) | **⚠️ HIGH (`SEC-AUD-02`)** — see below |
| `AppointmentBookingFlowAction` | `with sharing` | `WITH USER_MODE` + `AccessLevel.USER_MODE` | No | No | ✅ Good (`isCreateable()` guards; depends on Contact sharing once Receptionists onboard) |
| `AppointmentTrigger` / `Handler` | inherits `with sharing` | delegates | No | No | ✅ Clean; delegates to `AppointmentBookingService` |
| `MediBookSelectors` | `with sharing` | `WITH USER_MODE` | No | No | ✅ Clean |
| `MediBookSecurityUtil` | `with sharing` | `Security.stripInaccessible` + describe checks | No | No | ✅ Clean (100% coverage) |
| `LabResultResource` | `global with sharing` | REST `@HttpPost` | No | No | ✅ Clean (400/403/500 safe errors; standard OAuth/Session auth required) |
| `LabResultService` | `with sharing` | `WITH USER_MODE` + `AccessLevel.USER_MODE` | No | No | **MEDIUM (`SEC-AUD-03`)** — integration user needs `Lab_Order__c` access under `Private` parent OWD |
| `PinCodeQueueable` | `with sharing` | `WITH USER_MODE` + `AccessLevel.USER_MODE` | No | Address lookup only | **MEDIUM (`SEC-AUD-04`)** — `endpointBase` param should validate `callout:` prefix |

---

## 2. Detailed Findings

### `SEC-AUD-01` — **HIGH**: `AppointmentBookingService.validateAndPreventConflicts()`
- **Evidence:** Class line 6 is `public with sharing class AppointmentBookingService`, while comment on line 81 assumes *"system context for true conflict visibility"*. Under live `Private` OWD, `AppointmentTrigger` enforces `with sharing`.
- **Impact / Failure Scenario:** Two different Receptionists (or non-admin users) without cross-ownership sharing can simultaneously book overlapping appointments for the same doctor because User B's conflict query cannot see User A's `Appointment__c`.
- **Remediation:** Move the `Doctor__c FOR UPDATE` lock + conflict query into a minimal `private without sharing class ConflictChecker` returning only a `Boolean` conflict flag (zero record/PII leakage).

### `SEC-AUD-02` — **HIGH**: `SlotService.getAvailableSlots()`
- **Evidence:** `SlotService.cls` line 6 (`with sharing`) and line 75 (`WITH USER_MODE`) query `Appointment__c` occupancy.
- **Impact / Failure Scenario:** Under live `Private` OWD, non-owner users browsing `slotPicker` will not see appointments owned by others, causing already-booked slots to appear available.
- **Remediation:** Query only `Start__c, End__c` occupancy via a minimal `without sharing` helper (zero patient PII returned).

### `SEC-AUD-03` — **MEDIUM**: `LabResultService` Under `Private` Parent OWD
- **Evidence:** `Lab_Order__c` is `ControlledByParent` via `Appointment__c` (now `Private`). `LabResultService` uses `WITH USER_MODE` and `AccessLevel.USER_MODE`.
- **Impact / Failure Scenario:** A dedicated lab integration user without `ViewAll`/`ModifyAll` (or explicit sharing) on `Appointment__c` will receive `Lab Order not found.` for orders owned by other users.
- **Remediation:** Grant the dedicated integration user a least-privilege Integration Permission Set when provisioning production REST access.

### `SEC-AUD-04` — **MEDIUM**: `PinCodeQueueable` Configurable `endpointBase`
- **Evidence:** `public PinCodeQueueable(Set<Id> contactIds, String endpointBase)` accepts an arbitrary string endpoint.
- **Impact:** If ever invoked from untrusted input, could allow unexpected outbound target (mitigated today by Remote Site Settings & no active caller / no Named Credential configured).
- **Remediation:** Enforce `endpointBase.startsWith('callout:')` or make the 2-arg constructor `@TestVisible`.

### `SEC-AUD-05` — **INFORMATIONAL**: `LabResultService.parseEntry()` Datetime Deserialization
- **Evidence:** Line 222 builds `'"' + ((String) timeObj).trim() + '"'` inside `JSON.deserialize()`.
- **Impact:** Malformed quotes throw `JSONException`, caught safely as an item validation error (no injection). Consider strict ISO-8601 regex validation for cleaner input hygiene.
