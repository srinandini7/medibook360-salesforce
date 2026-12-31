@IsTest
private class AppointmentBookingFlowActionTest {
    @TestSetup
    static void setupData() {
        Hospital__c h1 = TestDataFactory.createHospital('FHOSP-01', 'Flow Hosp One', true);
        Hospital__c h2 = TestDataFactory.createHospital('FHOSP-02', 'Flow Hosp Two', true);
        Department__c d1 = TestDataFactory.createDepartment(h1.Id, 'FDEPT-01', 'Flow Dept One', true);
        Department__c d2 = TestDataFactory.createDepartment(h2.Id, 'FDEPT-02', 'Flow Dept Two', true);
        TestDataFactory.createDoctor(d1.Id, 'FMED-001', 'Dr. Flow Active', true);
        Doctor__c inactiveDoc = TestDataFactory.createDoctor(d1.Id, 'FMED-002', 'Dr. Flow Inactive', false);
        inactiveDoc.Active__c = false;
        insert inactiveDoc;
        TestDataFactory.createPatient('FMRN-001', 'FlowPatient', '9666666666', Date.newInstance(1996, 8, 12), true);
        Assert.isNotNull(d2.Id, 'Second department should exist for mismatch test');
    }

    private static AppointmentBookingFlowAction.BookingRequest buildReq(
        Id hospId, Id deptId, Id docId, Id patId, String apptType, Datetime startDt
    ) {
        AppointmentBookingFlowAction.BookingRequest r = new AppointmentBookingFlowAction.BookingRequest();
        r.hospitalId = hospId;
        r.departmentId = deptId;
        r.doctorId = docId;
        r.patientId = patId;
        r.appointmentType = apptType;
        r.selectedSlotStart = startDt;
        r.reasonForVisit = 'Flow test visit';
        return r;
    }

    @IsTest
    static void testSuccessfulBookingAndOverlapRejection() {
        Hospital__c h1 = [SELECT Id FROM Hospital__c WHERE Hospital_Code__c = 'FHOSP-01' LIMIT 1];
        Department__c d1 = [SELECT Id FROM Department__c WHERE Department_Code__c = 'FDEPT-01' LIMIT 1];
        Doctor__c doc = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'FMED-001' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'FMRN-001' LIMIT 1];
        Datetime slot = Datetime.newInstance(Date.today().addDays(2), Time.newInstance(11, 0, 0, 0));

        Test.startTest();
        List<AppointmentBookingFlowAction.BookingResult> ok = AppointmentBookingFlowAction.bookAppointments(
            new List<AppointmentBookingFlowAction.BookingRequest>{ buildReq(h1.Id, d1.Id, doc.Id, pat.Id, MediBookConstants.APPT_TYPE_NEW, slot) }
        );
        List<AppointmentBookingFlowAction.BookingResult> dup = AppointmentBookingFlowAction.bookAppointments(
            new List<AppointmentBookingFlowAction.BookingRequest>{ buildReq(h1.Id, d1.Id, doc.Id, pat.Id, MediBookConstants.APPT_TYPE_NEW, slot) }
        );
        Test.stopTest();

        Assert.isTrue(ok[0].success, 'Valid booking request must succeed');
        Assert.isNotNull(ok[0].appointmentId, 'Appointment Id must be returned');
        Assert.isFalse(dup[0].success, 'Overlapping duplicate booking must be rejected');

        Appointment__c saved = [SELECT Status__c, Start__c, End__c FROM Appointment__c WHERE Id = :ok[0].appointmentId];
        Assert.areEqual(MediBookConstants.APPT_STATUS_BOOKED, saved.Status__c, 'Saved status must be Booked');
        Assert.areEqual(slot.addMinutes(30), saved.End__c, 'End time should equal Start + 30 min');
    }

    @IsTest
    static void testValidationErrors() {
        Hospital__c h1 = [SELECT Id FROM Hospital__c WHERE Hospital_Code__c = 'FHOSP-01' LIMIT 1];
        Hospital__c h2 = [SELECT Id FROM Hospital__c WHERE Hospital_Code__c = 'FHOSP-02' LIMIT 1];
        Department__c d1 = [SELECT Id FROM Department__c WHERE Department_Code__c = 'FDEPT-01' LIMIT 1];
        Department__c d2 = [SELECT Id FROM Department__c WHERE Department_Code__c = 'FDEPT-02' LIMIT 1];
        Doctor__c doc = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'FMED-001' LIMIT 1];
        Doctor__c inactiveDoc = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'FMED-002' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'FMRN-001' LIMIT 1];
        Datetime validSlot = Datetime.newInstance(Date.today().addDays(3), Time.newInstance(10, 0, 0, 0));

        List<AppointmentBookingFlowAction.BookingRequest> reqs = new List<AppointmentBookingFlowAction.BookingRequest>{
            buildReq(h1.Id, d1.Id, doc.Id, null, MediBookConstants.APPT_TYPE_NEW, validSlot),                  // missing patient
            buildReq(h1.Id, d1.Id, doc.Id, pat.Id, MediBookConstants.APPT_TYPE_NEW, null),                   // missing slot
            buildReq(h1.Id, d1.Id, doc.Id, pat.Id, MediBookConstants.APPT_TYPE_NEW, Datetime.now().addDays(-1)), // past
            buildReq(h1.Id, d1.Id, doc.Id, pat.Id, MediBookConstants.APPT_TYPE_NEW, Datetime.now().addDays(45)), // >30 days
            buildReq(h1.Id, d1.Id, doc.Id, pat.Id, 'BadType', validSlot),                                    // invalid type
            buildReq(h2.Id, d1.Id, doc.Id, pat.Id, MediBookConstants.APPT_TYPE_NEW, validSlot),              // hosp/dept mismatch
            buildReq(h1.Id, d1.Id, inactiveDoc.Id, pat.Id, MediBookConstants.APPT_TYPE_NEW, validSlot),      // inactive doc
            buildReq(h1.Id, d2.Id, doc.Id, pat.Id, MediBookConstants.APPT_TYPE_NEW, validSlot)               // dept/doc mismatch
        };

        Test.startTest();
        List<AppointmentBookingFlowAction.BookingResult> res = AppointmentBookingFlowAction.bookAppointments(reqs);
        List<AppointmentBookingFlowAction.BookingResult> emptyRes = AppointmentBookingFlowAction.bookAppointments(new List<AppointmentBookingFlowAction.BookingRequest>());
        Test.stopTest();

        Assert.areEqual(0, emptyRes.size(), 'Empty input list returns empty result list');
        for (Integer i = 0; i < res.size(); i++) {
            Assert.isFalse(res[i].success, 'Validation case ' + i + ' must fail');
            Assert.isNotNull(res[i].errorMessage, 'Validation case ' + i + ' must return an error message');
        }
    }

    @IsTest
    static void testLockFailureAndBulk200() {
        Hospital__c h1 = [SELECT Id FROM Hospital__c WHERE Hospital_Code__c = 'FHOSP-01' LIMIT 1];
        Department__c d1 = [SELECT Id FROM Department__c WHERE Department_Code__c = 'FDEPT-01' LIMIT 1];
        Doctor__c doc = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'FMED-001' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'FMRN-001' LIMIT 1];

        AppointmentBookingService.simulateLockError = true;
        List<AppointmentBookingFlowAction.BookingResult> lockRes = AppointmentBookingFlowAction.bookAppointments(
            new List<AppointmentBookingFlowAction.BookingRequest>{
                buildReq(h1.Id, d1.Id, doc.Id, pat.Id, MediBookConstants.APPT_TYPE_NEW, Datetime.newInstance(Date.today().addDays(4), Time.newInstance(10, 0, 0, 0)))
            }
        );
        AppointmentBookingService.simulateLockError = false;
        Assert.isFalse(lockRes[0].success, 'Simulated lock failure must return failure result');

        List<AppointmentBookingFlowAction.BookingRequest> bulkReqs = new List<AppointmentBookingFlowAction.BookingRequest>();
        Datetime base = Datetime.newInstance(Date.today().addDays(5), Time.newInstance(0, 0, 0, 0));
        for (Integer i = 0; i < 200; i++) {
            bulkReqs.add(buildReq(h1.Id, d1.Id, doc.Id, pat.Id, MediBookConstants.APPT_TYPE_FOLLOW_UP, base.addMinutes(i * 30)));
        }

        Test.startTest();
        List<AppointmentBookingFlowAction.BookingResult> bulkRes = AppointmentBookingFlowAction.bookAppointments(bulkReqs);
        Test.stopTest();

        Integer okCount = 0;
        for (AppointmentBookingFlowAction.BookingResult br : bulkRes) {
            if (br.success) {
                okCount++;
            }
        }
        Assert.areEqual(200, okCount, 'All 200 non-overlapping bulk bookings must succeed');
    }
}
