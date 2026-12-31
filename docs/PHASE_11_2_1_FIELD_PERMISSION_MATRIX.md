# MediBook 360 — Phase 11.2.1: Field-by-Field Permission Matrix

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Branch / Baseline Commit:** `phase-11-2-security-remediation` / `52048f4`  
**Status:** **DESIGN / APPROVAL REVIEW ONLY — NO LIVE DEPLOYMENT**

---

## 1. Purpose

Provide an exact, least-privilege field-level security (FLS) specification for the six pending MediBook 360 fields across the four custom Permission Sets, based strictly on retrieved field metadata (`force-app/main/default/objects/`), Permission Set definitions (`force-app/main/default/permissionsets/`), and verified code/Flow/report references.

**Guiding rules applied:**
- Preserve least privilege: grant Read/Edit only where the persona genuinely requires the field.
- Never grant Edit to formula or AutoNumber fields (none of these 6 are formula or AutoNumber — verified below).
- Do not grant access to financial or billing fields (`Invoice__c`, `Invoice_Line__c`, `Payment__c`) to clinical (`MediBook_Doctor`) or front-desk (`MediBook_Receptionist`) personas.
- Keep `viewAllFields = false` on all four Permission Sets.

---

## 2. Verified Metadata of the Six Pending Fields

| # | Object.Field | Type / Config | Formula / AutoNumber? | Required (Schema)? | Createable / Updateable (API) | External ID / Unique | Default Value | Verified Usage (Apex / Flow / Reports) |
|---|---|---|---|---|---|---|---|---|
| 1 | `Appointment__c.Appointment_Code__c` | Text(40) | No | No | Yes / Yes | `externalId=true`, `unique=true`, `caseSensitive=false` | None | Data Loader / upsert key; no Apex/Flow/Report reference |
| 2 | `Appointment__c.Hospital__c` | Lookup(`Hospital__c`), `deleteConstraint=SetNull` | No | No | Yes / Yes | No | None | `AppointmentBookingFlowAction.cls` (L116 `isCreateable()` guard) |
| 3 | `Appointment__c.Department__c` | Lookup(`Department__c`), `deleteConstraint=SetNull` | No | No | Yes / Yes | No | None | `AppointmentBookingFlowAction.cls` (L119 `isCreateable()` guard); Reports `D1_Appointments_Today`, `D3_Appointments_per_Day`, `R1_Appointments_by_Hospital_Dept_Status`, `R2_No_Show_Rate_by_Department` |
| 4 | `Invoice__c.Invoice_Number__c` | Text(40) | No | No | Yes / Yes | `externalId=true`, `unique=true`, `caseSensitive=false` | None | Data Loader / upsert key; `TestDataFactory.cls` (L157) |
| 5 | `Invoice_Line__c.Line_Item_Code__c` | Text(40) | No | No | Yes / Yes | `externalId=true`, `unique=true`, `caseSensitive=false` | None | Data Loader / upsert key; `TestDataFactory.cls` (L173) |
| 6 | `Payment__c.Status__c` | Restricted Picklist (`Pending`, `Completed`, `Failed`, `Refunded`), `trackHistory=true` | No | No | Yes / Yes | No | `Pending` | `MediBookConstants.cls` (L34); `TestDataFactory.cls` (L181–182) |

*Note on CRUD baseline:* `MediBook_Hospital_Administrator` already has CRUD on all 6 parent objects; `MediBook_Receptionist` has CRUD (`R/C/E`) on `Appointment__c` only (no access to `Invoice__c`, `Invoice_Line__c`, `Payment__c`); `MediBook_Doctor` has `R/E` on `Appointment__c` only (no access to `Invoice__c`, `Invoice_Line__c`, `Payment__c`); `MediBook_Billing_Staff` has `R` on `Appointment__c` and `R/C/E` on `Invoice__c`, `Invoice_Line__c`, `Payment__c`.

---

## 3. Recommended Read / Edit Matrix (Least Privilege)

Legend: **R/E** = `readable=true, editable=true` · **R** = `readable=true, editable=false` · **—** = No FLS entry (hidden)

| Field | `MediBook_Hospital_Administrator` | `MediBook_Receptionist` | `MediBook_Doctor` | `MediBook_Billing_Staff` | Rationale |
|---|---|---|---|---|---|
| `Appointment__c.Appointment_Code__c` | **R/E** | **R** | **R** | **R** | External ID upsert key. Only Admin/integration manages or corrects codes; Receptionist, Doctor, and Billing only need read visibility for reference/lookup. |
| `Appointment__c.Hospital__c` | **R/E** | **R/E** | **R** | **R** | Receptionist & Admin set this during booking (`AppointmentBookingFlowAction.cls` checks `isCreateable()`). Doctor & Billing read only for context/reporting. |
| `Appointment__c.Department__c` | **R/E** | **R/E** | **R** | **R** | Receptionist & Admin set this during booking (`AppointmentBookingFlowAction.cls` checks `isCreateable()`). Required for Reports `D1`, `D3`, `R1`, `R2`. Doctor & Billing read only. |
| `Invoice__c.Invoice_Number__c` | **R/E** | **—** | **—** | **R/E** | Billing identifier/External ID. Receptionist and Doctor have no `Invoice__c` object permission. Admin and Billing manage invoices. |
| `Invoice_Line__c.Line_Item_Code__c` | **R/E** | **—** | **—** | **R/E** | Billing line External ID. Receptionist and Doctor have no `Invoice_Line__c` object permission. Admin and Billing manage invoice lines. |
| `Payment__c.Status__c` | **R/E** | **—** | **—** | **R/E** | Payment lifecycle picklist (history-tracked). Receptionist and Doctor have no `Payment__c` object permission. Admin and Billing process payments. |

*Alternative stricter option for `Appointment_Code__c` (note for reviewer):* If external IDs are strictly maintained by integration/Admin Data Loader only, keep **R/E** on Admin (already shown) and **R** on Receptionist/Doctor/Billing — or **—** on Doctor if doctors never reference external appointment codes.

---

## 4. Exact Proposed XML Additions (Not Yet Applied)

> **Approval Required:** These `<fieldPermissions>` blocks are **proposed only**. `force-app/main/default/permissionsets/*.permissionset-meta.xml` has **not** been modified.

### 4.1 `MediBook_Hospital_Administrator.permissionset-meta.xml` (+6 entries)

```xml
    <fieldPermissions>
        <editable>true</editable>
        <field>Appointment__c.Appointment_Code__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>true</editable>
        <field>Appointment__c.Hospital__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>true</editable>
        <field>Appointment__c.Department__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>true</editable>
        <field>Invoice__c.Invoice_Number__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>true</editable>
        <field>Invoice_Line__c.Line_Item_Code__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>true</editable>
        <field>Payment__c.Status__c</field>
        <readable>true</readable>
    </fieldPermissions>
```

### 4.2 `MediBook_Receptionist.permissionset-meta.xml` (+3 entries)

```xml
    <fieldPermissions>
        <editable>false</editable>
        <field>Appointment__c.Appointment_Code__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>true</editable>
        <field>Appointment__c.Hospital__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>true</editable>
        <field>Appointment__c.Department__c</field>
        <readable>true</readable>
    </fieldPermissions>
```

### 4.3 `MediBook_Doctor.permissionset-meta.xml` (+3 entries)

```xml
    <fieldPermissions>
        <editable>false</editable>
        <field>Appointment__c.Appointment_Code__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>false</editable>
        <field>Appointment__c.Hospital__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>false</editable>
        <field>Appointment__c.Department__c</field>
        <readable>true</readable>
    </fieldPermissions>
```

### 4.4 `MediBook_Billing_Staff.permissionset-meta.xml` (+6 entries)

```xml
    <fieldPermissions>
        <editable>false</editable>
        <field>Appointment__c.Appointment_Code__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>false</editable>
        <field>Appointment__c.Hospital__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>false</editable>
        <field>Appointment__c.Department__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>true</editable>
        <field>Invoice__c.Invoice_Number__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>true</editable>
        <field>Invoice_Line__c.Line_Item_Code__c</field>
        <readable>true</readable>
    </fieldPermissions>
    <fieldPermissions>
        <editable>true</editable>
        <field>Payment__c.Status__c</field>
        <readable>true</readable>
    </fieldPermissions>
```

---

## 5. Total Delta Summary

- Total new `<fieldPermissions>` rows proposed across 4 Permission Sets: **18** (Admin: 6, Receptionist: 3, Doctor: 3, Billing: 6).
- Existing `<fieldPermissions>` rows preserved unchanged (Admin: 4, Receptionist: 3, Doctor: 1, Billing: 3).
- Object CRUD, tab settings, and `viewAllFields` remain **unchanged**.
