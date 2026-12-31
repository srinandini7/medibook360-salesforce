# MediBook 360 — Entity Relationship Diagram

This Mermaid ER diagram reflects the canonical 12-object schema defined in [DATABASE_DESIGN.md](DATABASE_DESIGN.md), [DATA_DICTIONARY.md](DATA_DICTIONARY.md), and [RELATIONSHIP_MATRIX.md](RELATIONSHIP_MATRIX.md).

- `||--o{` indicates Lookup (1-to-many)
- `||--|{` indicates Master-Detail (`Invoice__c` to `Invoice_Line_Item__c`)
- `PK` = Salesforce Record `Id`, `UK` = Unique / External ID

```mermaid
erDiagram
    HOSPITAL__C {
        id Id PK
        string Hospital_Code__c UK
        string Name
        string City__c
        string Hospital_Type__c
        boolean Is_Active__c
    }

    DEPARTMENT__C {
        id Id PK
        string Department_Code__c UK
        string Name
        id Hospital__c FK
        id Head_Of_Department__c FK
        boolean Is_Active__c
    }

    DOCTOR__C {
        id Id PK
        string Medical_Registration_Number__c UK
        string First_Name__c
        string Last_Name__c
        string Email__c UK
        string Specialization__c
        id Primary_Department__c FK
        currency Consultation_Fee__c
        string Status__c
    }

    HOSPITAL_DOCTOR__C {
        id Id PK
        string Hospital_Doctor_Code__c UK
        id Hospital__c FK
        id Doctor__c FK
        id Department__c FK
        string Role__c
        boolean Is_Active__c
    }

    DOCTOR_SCHEDULE__C {
        id Id PK
        string Schedule_Code__c UK
        id Doctor__c FK
        id Hospital__c FK
        id Department__c FK
        date Schedule_Date__c
        time Start_Time__c
        time End_Time__c
        number Max_Appointments__c
        number Booked_Count__c
        string Status__c
    }

    PATIENT__C {
        id Id PK
        string Patient_Code__c UK
        string First_Name__c
        string Last_Name__c
        date Date_Of_Birth__c
        string Phone__c
        string Email__c
        string Blood_Group__c
    }

    APPOINTMENT__C {
        id Id PK
        string Appointment_Code__c UK
        id Patient__c FK
        id Doctor__c FK
        id Doctor_Schedule__c FK
        id Hospital__c FK
        id Department__c FK
        date Appointment_Date__c
        time Appointment_Start_Time__c
        string Status__c
    }

    LAB_TEST__C {
        id Id PK
        string Test_Code__c UK
        string Name
        string Category__c
        currency Standard_Price__c
        boolean Is_Active__c
    }

    TEST_ORDER__C {
        id Id PK
        string Order_Code__c UK
        id Appointment__c FK
        id Patient__c FK
        id Lab_Test__c FK
        id Ordered_By__c FK
        datetime Order_Date__c
        string Status__c
        currency Price_At_Order__c
    }

    INVOICE__C {
        id Id PK
        string Invoice_Number__c UK
        id Patient__c FK
        id Appointment__c FK
        id Hospital__c FK
        date Invoice_Date__c
        date Due_Date__c
        currency Total_Amount__c
        currency Paid_Amount__c
        string Status__c
    }

    INVOICE_LINE_ITEM__C {
        id Id PK
        string Line_Item_Code__c UK
        id Invoice__c FK
        string Item_Type__c
        id Lab_Test__c FK
        id Test_Order__c FK
        number Quantity__c
        currency Unit_Price__c
        currency Line_Total__c
    }

    PAYMENT__C {
        id Id PK
        string Payment_Reference__c UK
        id Invoice__c FK
        id Patient__c FK
        datetime Payment_Date__c
        currency Amount__c
        string Payment_Method__c
        string Status__c
    }

    HOSPITAL__C ||--o{ DEPARTMENT__C : "contains"
    DOCTOR__C o|--o{ DEPARTMENT__C : "heads (optional)"
    DEPARTMENT__C o|--o{ DOCTOR__C : "primary dept (optional)"

    HOSPITAL__C ||--o{ HOSPITAL_DOCTOR__C : "assigns"
    DOCTOR__C ||--o{ HOSPITAL_DOCTOR__C : "assigned to"
    DEPARTMENT__C o|--o{ HOSPITAL_DOCTOR__C : "scoped to (optional)"

    DOCTOR__C ||--o{ DOCTOR_SCHEDULE__C : "works"
    HOSPITAL__C ||--o{ DOCTOR_SCHEDULE__C : "hosts"
    DEPARTMENT__C o|--o{ DOCTOR_SCHEDULE__C : "for dept (optional)"

    PATIENT__C ||--o{ APPOINTMENT__C : "books"
    DOCTOR__C ||--o{ APPOINTMENT__C : "conducts"
    DOCTOR_SCHEDULE__C o|--o{ APPOINTMENT__C : "allocated slot (optional)"
    HOSPITAL__C ||--o{ APPOINTMENT__C : "held at"
    DEPARTMENT__C o|--o{ APPOINTMENT__C : "in dept (optional)"

    APPOINTMENT__C ||--o{ TEST_ORDER__C : "generates"
    PATIENT__C ||--o{ TEST_ORDER__C : "receives"
    LAB_TEST__C ||--o{ TEST_ORDER__C : "catalog item"
    DOCTOR__C ||--o{ TEST_ORDER__C : "orders"

    PATIENT__C ||--o{ INVOICE__C : "billed to"
    APPOINTMENT__C o|--o{ INVOICE__C : "source visit (optional)"
    HOSPITAL__C ||--o{ INVOICE__C : "issued by"

    INVOICE__C ||--|{ INVOICE_LINE_ITEM__C : "master-detail items"
    LAB_TEST__C o|--o{ INVOICE_LINE_ITEM__C : "references test (optional)"
    TEST_ORDER__C o|--o{ INVOICE_LINE_ITEM__C : "bills order (optional)"

    INVOICE__C ||--o{ PAYMENT__C : "paid via"
    PATIENT__C ||--o{ PAYMENT__C : "made by"
```
