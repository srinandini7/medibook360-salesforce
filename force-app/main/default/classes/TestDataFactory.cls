/**
 * Shared synthetic test data factory for MediBook 360 Apex tests.
 * Uses External IDs and zero hardcoded Salesforce IDs or real PII.
 */
@IsTest
public class TestDataFactory {
    public static Hospital__c createHospital(String code, String name, Boolean doInsert) {
        Hospital__c h = new Hospital__c(
            Name = name,
            Hospital_Code__c = code,
            Country__c = 'India',
            State__c = 'Karnataka',
            Phone__c = '(900) 555-0100'
        );
        if (doInsert) {
            insert h;
        }
        return h;
    }

    public static Department__c createDepartment(Id hospitalId, String code, String name, Boolean doInsert) {
        Department__c d = new Department__c(
            Name = name,
            Department_Code__c = code,
            Hospital__c = hospitalId,
            Floor__c = 1
        );
        if (doInsert) {
            insert d;
        }
        return d;
    }

    public static Doctor__c createDoctor(Id departmentId, String regNo, String name, Boolean doInsert) {
        Doctor__c doc = new Doctor__c(
            Name = name,
            Medical_Registration_Number__c = regNo,
            Department__c = departmentId,
            Specialisation__c = 'General Medicine',
            Consultation_Fee__c = 500,
            Follow_up_Fee__c = 300,
            Slot_Length_in_Minutes__c = 30,
            Active__c = true
        );
        if (doInsert) {
            insert doc;
        }
        return doc;
    }

    public static Doctor_Schedule__c createSchedule(
        Id doctorId,
        String extId,
        String dayOfWeek,
        Time startTime,
        Time endTime,
        Time breakStart,
        Time breakEnd,
        Boolean doInsert
    ) {
        Doctor_Schedule__c sch = new Doctor_Schedule__c(
            Doctor__c = doctorId,
            Schedule_External_ID__c = extId,
            Day_of_Week__c = dayOfWeek,
            Start_Time__c = startTime,
            End_Time__c = endTime,
            Break_Start__c = breakStart,
            Break_End__c = breakEnd
        );
        if (doInsert) {
            insert sch;
        }
        return sch;
    }

    public static Contact createPatient(String mrn, String lastName, String mobile, Date dob, Boolean doInsert) {
        Contact c = new Contact(
            FirstName = 'Test',
            LastName = lastName,
            Medical_Record_Number__c = mrn,
            MobilePhone = mobile,
            Date_of_Birth__c = dob,
            DOB_Match_Key__c = (dob == null ? null : String.valueOf(dob))
        );
        if (doInsert) {
            insert c;
        }
        return c;
    }

    public static Appointment__c createAppointment(
        Id patientId,
        Id doctorId,
        Datetime startDt,
        Datetime endDt,
        String apptType,
        String status,
        Boolean doInsert
    ) {
        Appointment__c a = new Appointment__c(
            Patient__c = patientId,
            Doctor__c = doctorId,
            Start__c = startDt,
            End__c = endDt,
            Type__c = apptType,
            Status__c = status
        );
        if (doInsert) {
            insert a;
        }
        return a;
    }

    public static Lab_Test__c createLabTest(String code, String name, Decimal price, Boolean doInsert) {
        Lab_Test__c lt = new Lab_Test__c(
            Name = name,
            Test_Code__c = code,
            Price__c = price,
            Sample_Type__c = 'Blood',
            Expected_Turnaround_Hours__c = 24
        );
        if (doInsert) {
            insert lt;
        }
        return lt;
    }

    public static Lab_Order__c createLabOrder(
        Id appointmentId,
        Id labTestId,
        String extRef,
        String status,
        Boolean doInsert
    ) {
        Lab_Order__c lo = new Lab_Order__c(
            Appointment__c = appointmentId,
            Lab_Test__c = labTestId,
            External_Lab_Reference__c = extRef,
            Status__c = status
        );
        if (doInsert) {
            insert lo;
        }
        return lo;
    }

    public static Invoice__c createInvoice(Id patientId, Id appointmentId, String invoiceNum, String status, Boolean doInsert) {
        Invoice__c inv = new Invoice__c(
            Patient__c = patientId,
            Appointment__c = appointmentId,
            Invoice_Date__c = Date.today(),
            Status__c = status,
            Amount_Paid__c = 0,
            Waiver_Approved__c = false
        );
        if (String.isNotBlank(invoiceNum)) {
            inv.Invoice_Number__c = invoiceNum;
        }
        if (doInsert) {
            insert inv;
        }
        return inv;
    }

    public static Invoice_Line__c createInvoiceLine(Id invoiceId, String lineCode, String description, Decimal qty, Decimal unitPrice, Boolean doInsert) {
        Invoice_Line__c line = new Invoice_Line__c(
            Invoice__c = invoiceId,
            Description__c = description,
            Quantity__c = qty,
            Unit_Price__c = unitPrice
        );
        if (String.isNotBlank(lineCode)) {
            line.Line_Item_Code__c = lineCode;
        }
        if (doInsert) {
            insert line;
        }
        return line;
    }

    public static Payment__c createPayment(Id invoiceId, Id patientId, String ref, Decimal amount, String method, String status, Boolean doInsert) {
        Payment__c p = new Payment__c(
            Invoice__c = invoiceId,
            Patient__c = patientId,
            Payment_Reference__c = ref,
            Payment_Date__c = Datetime.now(),
            Amount__c = amount,
            Payment_Method__c = method
        );
        if (String.isNotBlank(status)) {
            p.Status__c = status;
        }
        if (doInsert) {
            insert p;
        }
        return p;
    }

    public static User createPlatformTestUser(String uniqueSuffix, Boolean doInsert) {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard Platform User' LIMIT 1];
        String uname = 'mbdoc.' + uniqueSuffix + '@medibook360.test.invalid';
        User u = new User(
            FirstName = 'Platform',
            LastName = 'Doctor' + uniqueSuffix,
            Alias = ('pd' + uniqueSuffix).left(8),
            Email = uname,
            Username = uname,
            ProfileId = p.Id,
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_IN',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        if (doInsert) {
            insert u;
        }
        return u;
    }
}
