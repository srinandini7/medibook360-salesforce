# MediBook 360 — Revised Relationship Matrix (Option A)

## Existing Preserved Relationships (Do Not Alter)

| # | Parent Object | Child Object | Field API Name | Type | Req/Opt | Status |
| :---: | :--- | :--- | :--- | :--- | :---: | :--- |
| 1 | `Hospital__c` | `Department__c` | `Hospital__c` | Lookup | Req | Preserved |
| 2 | `User` *(Standard)* | `Department__c` | `Head_of_Department__c` | Lookup | Opt | Preserved |
| 3 | `Department__c` | `Doctor__c` | `Department__c` | Lookup | Opt | Preserved |
| 4 | `User` *(Standard)* | `Doctor__c` | `User__c` | Lookup | Opt | Preserved |
| 5 | `Doctor__c` | `Doctor_Schedule__c` | `Doctor__c` | Lookup | Req | Preserved (`Doctor__r.Medical_Registration_Number__c`) |
| 6 | `Contact` *(Patient)* | `Appointment__c` | `Patient__c` | Lookup | Req | Preserved |
| 7 | `Doctor__c` | `Appointment__c` | `Doctor__c` | Lookup | Req | Preserved |
| 8 | `Appointment__c` | `Lab_Order__c` | `Appointment__c` | Lookup | Req | Preserved |
| 9 | `Lab_Test__c` | `Lab_Order__c` | `Lab_Test__c` | Lookup | Req | Preserved |
| 10 | `Appointment__c` | `Consultation_Note__c` | `Appointment__c` | Lookup | Opt | Preserved |
| 11 | `Contact` *(Patient)* | `Invoice__c` | `Patient__c` | Lookup | Opt | Preserved |
| 12 | `Appointment__c` | `Invoice__c` | `Appointment__c` | Lookup | Opt | Preserved |
| 13 | `Invoice__c` | `Invoice_Line__c` | `Invoice__c` | Lookup | Req | Preserved |

## Proposed Additive Relationships (Option A — All Optional / Non-Destructive)

| # | Parent Object | Child Object | Field API Name | Type | Req/Opt | Rationale |
| :---: | :--- | :--- | :--- | :--- | :---: | :--- |
| 14 | `Hospital__c` | `Doctor_Schedule__c` | `Hospital__c` | Lookup | Opt | Optional multi-hospital clarity on schedules |
| 15 | `Department__c` | `Doctor_Schedule__c` | `Department__c` | Lookup | Opt | Optional department reporting |
| 16 | `Doctor_Schedule__c` | `Appointment__c` | `Doctor_Schedule__c` | Lookup | Opt | Links booked visit back to shift |
| 17 | `Hospital__c` | `Appointment__c` | `Hospital__c` | Lookup | Opt | Direct facility reporting on visits |
| 18 | `Department__c` | `Appointment__c` | `Department__c` | Lookup | Opt | Direct department reporting on visits |
| 19 | `Doctor__c` | `Lab_Order__c` | `Ordered_By__c` | Lookup | Opt | Tracks ordering physician |
| 20 | `Hospital__c` | `Invoice__c` | `Hospital__c` | Lookup | Opt | Direct facility billing reporting |
| 21 | `Lab_Test__c` | `Invoice_Line__c` | `Lab_Test__c` | Lookup | Opt | Links charge line to catalog test |
| 22 | `Lab_Order__c` | `Invoice_Line__c` | `Lab_Order__c` | Lookup | Opt | Links charge line to lab order |
| 23 | `Invoice__c` | `Payment__c` *(new)* | `Invoice__c` | Lookup | Req | Multi-payment ledger; restrict delete |
| 24 | `Contact` *(Patient)* | `Payment__c` *(new)* | `Patient__c` | Lookup | Req | Patient payment ledger; restrict delete |

> **Zero Master-Detail changes:** Existing `Invoice_Line__c.Invoice__c` remains a `Lookup` (required) to avoid destructive conversion. All clinical and financial records remain protected from cascade deletion.
