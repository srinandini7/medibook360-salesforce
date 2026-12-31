# Phase 5.6 — R6 Appointments and Revenue by Hospital

- **API Name:** `MediBook_Operations/R6_Appointments_and_Revenue_by_Hospital`
- **Deployed Format:** `Summary` on `Invoice__c` grouped by `Hospital__c` (`Sum(Net_Payable__c)` = billed value; `Sum(Amount_Paid__c)` = collected value; `THIS_MONTH`).
- **Joined Report Note:** Metadata API rejected `MultiBlock` with unrelated `joinTable` (`Report is Obsolete`). Convert to a 2-block Joined Report in Lightning Report Builder by adding an `Appointments` block joined on the common Hospital field.
