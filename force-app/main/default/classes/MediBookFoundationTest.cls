@IsTest
private class MediBookFoundationTest {
    @TestSetup
    static void setupData() {
        Hospital__c hosp = TestDataFactory.createHospital('THOSP-001', 'Test General Hospital', true);
        Department__c dept = TestDataFactory.createDepartment(hosp.Id, 'TDEPT-001', 'Test Medicine', true);
        Doctor__c doc = TestDataFactory.createDoctor(dept.Id, 'TMED-9001', 'Dr. Test Alpha', true);
        TestDataFactory.createSchedule(
            doc.Id,
            'TSCH-001',
            'Monday',
            Time.newInstance(9, 0, 0, 0),
            Time.newInstance(17, 0, 0, 0),
            Time.newInstance(13, 0, 0, 0),
            Time.newInstance(14, 0, 0, 0),
            true
        );
        Contact pat = TestDataFactory.createPatient('TMRN-0001', 'PatientOne', '9000000001', Date.newInstance(1990, 1, 15), true);
        Datetime startDt = Datetime.newInstance(2026, 6, 1, 9, 0, 0);
        Appointment__c appt = TestDataFactory.createAppointment(
            pat.Id,
            doc.Id,
            startDt,
            startDt.addMinutes(30),
            MediBookConstants.APPT_TYPE_NEW,
            MediBookConstants.APPT_STATUS_BOOKED,
            true
        );
        Lab_Test__c lt = TestDataFactory.createLabTest('TLAB-001', 'Test CBC', 400, true);
        TestDataFactory.createLabOrder(appt.Id, lt.Id, 'TEXTREF-001', MediBookConstants.LAB_ORDER_ORDERED, true);
    }

    @IsTest
    static void testSelectorsPositive() {
        Doctor__c doc = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'TMED-9001' LIMIT 1];

        Test.startTest();
        List<Hospital__c> hospitals = MediBookSelectors.getHospitalsByCode(new Set<String>{ 'THOSP-001' });
        List<Doctor__c> doctors = MediBookSelectors.getDoctorsById(new Set<Id>{ doc.Id });
        List<Doctor_Schedule__c> schedules = MediBookSelectors.getSchedulesForDoctorAndDay(doc.Id, 'Monday');
        Map<String, Lab_Order__c> orders = MediBookSelectors.getLabOrdersByExternalRef(new Set<String>{ 'TEXTREF-001' });
        Test.stopTest();

        Assert.areEqual(1, hospitals.size(), 'Should return 1 hospital matching THOSP-001');
        Assert.areEqual(1, doctors.size(), 'Should return 1 doctor matching Id');
        Assert.areEqual(1, schedules.size(), 'Should return 1 Monday schedule');
        Assert.areEqual(1, orders.size(), 'Should return 1 lab order matching TEXTREF-001');
        Assert.areEqual(
            MediBookConstants.LAB_ORDER_ORDERED,
            orders.get('TEXTREF-001').Status__c,
            'Lab order initial status should be Ordered'
        );
    }

    @IsTest
    static void testSelectorsEmptyInputs() {
        Test.startTest();
        Assert.areEqual(0, MediBookSelectors.getHospitalsByCode(new Set<String>()).size(), 'Empty codes return 0 hospitals');
        Assert.areEqual(0, MediBookSelectors.getDoctorsById(null).size(), 'Null doctorIds return 0 doctors');
        Assert.areEqual(0, MediBookSelectors.getSchedulesForDoctorAndDay(null, '').size(), 'Blank inputs return 0 schedules');
        Assert.areEqual(0, MediBookSelectors.getLabOrdersByExternalRef(new Set<String>()).size(), 'Empty refs return 0 orders');
        Test.stopTest();
    }

    @IsTest
    static void testSecurityUtil() {
        List<Hospital__c> hospitals = [SELECT Id, Name FROM Hospital__c WHERE Hospital_Code__c = 'THOSP-001'];

        Test.startTest();
        MediBookSecurityUtil.ensureReadable(Hospital__c.SObjectType);
        MediBookSecurityUtil.ensureCreateable(Hospital__c.SObjectType);
        MediBookSecurityUtil.ensureUpdateable(Hospital__c.SObjectType);
        List<SObject> sanitized = MediBookSecurityUtil.stripInaccessible(AccessType.READABLE, hospitals);
        List<SObject> emptyResult = MediBookSecurityUtil.stripInaccessible(AccessType.READABLE, new List<SObject>());
        Test.stopTest();

        Assert.areEqual(1, sanitized.size(), 'Admin should retain access to hospital record');
        Assert.areEqual(0, emptyResult.size(), 'Empty list should remain empty');
    }

    @IsTest
    static void testBulkLabOrderLookup() {
        Appointment__c appt = [SELECT Id FROM Appointment__c LIMIT 1];
        Lab_Test__c lt = [SELECT Id FROM Lab_Test__c WHERE Test_Code__c = 'TLAB-001' LIMIT 1];

        List<Lab_Order__c> bulkOrders = new List<Lab_Order__c>();
        Set<String> refs = new Set<String>();
        for (Integer i = 0; i < 200; i++) {
            String ref = 'TBULK-REF-' + i;
            refs.add(ref);
            bulkOrders.add(TestDataFactory.createLabOrder(appt.Id, lt.Id, ref, MediBookConstants.LAB_ORDER_ORDERED, false));
        }
        insert bulkOrders;

        Test.startTest();
        Map<String, Lab_Order__c> found = MediBookSelectors.getLabOrdersByExternalRef(refs);
        Test.stopTest();

        Assert.areEqual(200, found.size(), 'Bulk selector query should return all 200 lab orders in 1 SOQL');
    }

    @IsTest
    static void testExceptionAndConstants() {
        MediBookException ex = new MediBookException('Sample domain error');
        Assert.areEqual('Sample domain error', ex.getMessage(), 'Exception message should match');
        Assert.areEqual(
            'No slots — the doctor is not available on this day',
            MediBookConstants.EMPTY_SLOTS_MESSAGE,
            'Empty slots message must match US-04 exact requirement'
        );
    }
}
