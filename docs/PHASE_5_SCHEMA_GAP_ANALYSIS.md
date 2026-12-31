# MediBook 360 — Phase 5 Schema Gap Analysis

| Story | Required Field / Value | Current Org Status | Gap / Action |
| :--- | :--- | :--- | :--- |
| **US-01** | `Lab_Order__c.External_Lab_Reference__c` | Exists (`Text(50)`, Unique, ExtID) | **None** |
| **US-01** | `Lab_Order__c.Result_Value__c` | Exists (`Text(255)`) | **None** |
| **US-01** | `Lab_Order__c.Reference_Range__c` | Exists (`Text(255)`) | **None** |
| **US-01** | `Lab_Order__c.Result_Received_At__c` | Exists (`DateTime`) | **None** |
| **US-01** | `Lab_Order__c.Status__c = 'Result Ready'` | Picklist contains `Result Ready` | **None** |
| **US-02** | `Contact.PIN_Lookup_Status__c` | Picklist: `[Success, Not Found, Failed]` | **None** |
| **US-04** | `Doctor_Schedule__c` recurring fields | `Day_of_Week__c`, `Start_Time__c`, `End_Time__c`, `Break_Start__c`, `Break_End__c` | **None** |
| **US-04** | `Doctor__c.Slot_Length_in_Minutes__c` | Exists (`Number`) | **None** (default 30 min if null in `SlotService`) |
| **US-04** | `Appointment__c.Start__c`, `End__c`, `Type__c`, `Status__c` | All exist; `Booked`/`Completed`/`No-show` present | **None** |
| **US-05 / US-06** | `Invoice__c.Status__c` | `[Draft, Issued, Paid, Cancelled]` | *Optional future note:* `Partially Paid` is not in picklist (no change proposed now). |
| **FLS Review** | `Appointment_Code__c`, `Invoice_Number__c`, `Line_Item_Code__c` | Deployed, no explicit FLS in the 4 Permission Sets | **Awaiting user approval before granting FLS.** |
| **US-03** | Trainer Bug Pack | Not in workspace | **Awaiting trainer Git repo URL.** |
| **US-05** | R4 Scheduled Email Recipient | Not specified | **Awaiting Billing Officer user confirmation.** |
| **Lab Tests** | `LAB-011`–`LAB-025` | Prepared locally | **HELD — do not import.** |
