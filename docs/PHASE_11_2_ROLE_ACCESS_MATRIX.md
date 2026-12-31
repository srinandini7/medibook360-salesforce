# MediBook 360 — Phase 11.2 Role Access Matrix (Target)

| Object | Hospital Admin | Receptionist | Doctor | Billing Staff |
| :--- | :---: | :---: | :---: | :---: |
| `Hospital__c` / `Department__c` / `Doctor__c` / `Lab_Test__c` | C,R,E,D | R | R | R |
| `Doctor_Schedule__c` | C,R,E,D | R | R,E *(own)* | — |
| `Contact` *(Patient)* | C,R,E | C,R,E | R *(own appts)* | R *(billing FLS)* |
| `Appointment__c` | C,R,E,VA | C,R,E | R,E *(own only)* | R |
| `Lab_Order__c` | C,R,E,VA | — | C,R,E *(own)* | R *(price/status)* |
| `Consultation_Note__c` | R,VA | **—** | C,R,E *(own only)* | **—** |
| `Invoice__c` / `Invoice_Line__c` / `Payment__c` | C,R,E,VA | **—** | **—** | C,R,E,VA |

*(No non-admin Delete permission on clinical or billing records.)*
