# MediBook 360 — Phase 11.2 Wave 1 Effective FLS Verification

**Date:** 2026-12-30  
**Org Alias / ID:** `MediBook360Org` / `00DgK00000l2sinUAA`  
**Deploy Reference:** `0AfgK00000gZ7OESA0`  
**Verification Method:** Live read-only SOQL against `FieldPermissions`, `PermissionSetAssignment`, and `Appointment__c`

---

## 1. Live `FieldPermissions` Query Result

Query executed on `MediBook360Org`:
```sql
SELECT Parent.Name, SobjectType, Field, PermissionsRead, PermissionsEdit
FROM FieldPermissions
WHERE Parent.Name IN ('MediBook_Hospital_Administrator','MediBook_Receptionist','MediBook_Doctor','MediBook_Billing_Staff')
  AND Field IN ('Appointment__c.Appointment_Code__c','Appointment__c.Hospital__c','Appointment__c.Department__c','Invoice__c.Invoice_Number__c','Invoice_Line__c.Line_Item_Code__c','Payment__c.Status__c')
ORDER BY Parent.Name, Field
```

**Total records returned:** **`18`** (exact 1:1 match with approved matrix; **0 missing, 0 extra, 0 mismatched**).

| Parent Permission Set | SObject | Field | `PermissionsRead` | `PermissionsEdit` | Matches Approved Matrix? |
|---|---|---|---|---|---|
| `MediBook_Billing_Staff` | `Appointment__c` | `Appointment__c.Appointment_Code__c` | `true` | `false` | ✅ Yes |
| `MediBook_Billing_Staff` | `Appointment__c` | `Appointment__c.Department__c` | `true` | `false` | ✅ Yes |
| `MediBook_Billing_Staff` | `Appointment__c` | `Appointment__c.Hospital__c` | `true` | `false` | ✅ Yes |
| `MediBook_Billing_Staff` | `Invoice_Line__c` | `Invoice_Line__c.Line_Item_Code__c` | `true` | `true` | ✅ Yes |
| `MediBook_Billing_Staff` | `Invoice__c` | `Invoice__c.Invoice_Number__c` | `true` | `true` | ✅ Yes |
| `MediBook_Billing_Staff` | `Payment__c` | `Payment__c.Status__c` | `true` | `true` | ✅ Yes |
| `MediBook_Doctor` | `Appointment__c` | `Appointment__c.Appointment_Code__c` | `true` | `false` | ✅ Yes |
| `MediBook_Doctor` | `Appointment__c` | `Appointment__c.Department__c` | `true` | `false` | ✅ Yes |
| `MediBook_Doctor` | `Appointment__c` | `Appointment__c.Hospital__c` | `true` | `false` | ✅ Yes |
| `MediBook_Hospital_Administrator` | `Appointment__c` | `Appointment__c.Appointment_Code__c` | `true` | `true` | ✅ Yes |
| `MediBook_Hospital_Administrator` | `Appointment__c` | `Appointment__c.Department__c` | `true` | `true` | ✅ Yes |
| `MediBook_Hospital_Administrator` | `Appointment__c` | `Appointment__c.Hospital__c` | `true` | `true` | ✅ Yes |
| `MediBook_Hospital_Administrator` | `Invoice_Line__c` | `Invoice_Line__c.Line_Item_Code__c` | `true` | `true` | ✅ Yes |
| `MediBook_Hospital_Administrator` | `Invoice__c` | `Invoice__c.Invoice_Number__c` | `true` | `true` | ✅ Yes |
| `MediBook_Hospital_Administrator` | `Payment__c` | `Payment__c.Status__c` | `true` | `true` | ✅ Yes |
| `MediBook_Receptionist` | `Appointment__c` | `Appointment__c.Appointment_Code__c` | `true` | `false` | ✅ Yes |
| `MediBook_Receptionist` | `Appointment__c` | `Appointment__c.Department__c` | `true` | `true` | ✅ Yes |
| `MediBook_Receptionist` | `Appointment__c` | `Appointment__c.Hospital__c` | `true` | `true` | ✅ Yes |

*(Financial fields `Invoice_Number__c`, `Line_Item_Code__c`, and `Payment__c.Status__c` are absent — hidden — on `MediBook_Doctor` and `MediBook_Receptionist` as approved.)*

---

## 2. Guardrail Counts Confirmed Unchanged

- `PermissionSetAssignment` across the 4 MediBook Permission Sets: **`0`**
- `Appointment__c` record count: **`0`**

---

## 3. Known Limitations

- Because no real named users are assigned to the 4 MediBook Permission Sets yet (`0` assignments) and OWD hardening is not yet approved, live end-user UI verification across personas cannot be performed without consuming user licences or modifying OWD/sharing.
