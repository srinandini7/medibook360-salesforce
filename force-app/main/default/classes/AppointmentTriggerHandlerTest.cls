@IsTest
private class AppointmentTriggerHandlerTest {
    @TestSetup
    static void setupData() {
        Hospital__c h = TestDataFactory.createHospital('AHOSP-01', 'Appt Test Hospital', true);
        Department__c d = TestDataFactory.createDepartment(h.Id, 'ADEPT-01', 'Appt Dept', true);
        TestDataFactory.createDoctor(d.Id, 'AMED-001', 'Dr. Appt One', true);
        TestDataFactory.createDoctor(d.Id, 'AMED-002', 'Dr. Appt Two', true);
        TestDataFactory.createPatient('AMRN-001', 'ApptPatient', '9222222222', Date.newInstance(1991, 3, 10), true);
    }

    @IsTest
    static void testOverlapScenarios() {
        Doctor__c d1 = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'AMED-001' LIMIT 1];
        Doctor__c d2 = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'AMED-002' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'AMRN-001' LIMIT 1];

        Datetime baseStart = Datetime.newInstance(Date.today().addDays(2), Time.newInstance(10, 0, 0, 0));
        Datetime baseEnd = baseStart.addMinutes(60); // 10:00 - 11:00
        TestDataFactory.createAppointment(pat.Id, d1.Id, baseStart, baseEnd, MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, true);

        Test.startTest();
        // Exact duplicate
        Database.SaveResult rExact = Database.insert(
            TestDataFactory.createAppointment(pat.Id, d1.Id, baseStart, baseEnd, MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, false),
            false
        );
        // Partial overlap
        Database.SaveResult rPartial = Database.insert(
            TestDataFactory.createAppointment(pat.Id, d1.Id, baseStart.addMinutes(30), baseEnd.addMinutes(30), MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, false),
            false
        );
        // Contained inside existing
        Database.SaveResult rInside = Database.insert(
            TestDataFactory.createAppointment(pat.Id, d1.Id, baseStart.addMinutes(15), baseEnd.addMinutes(-15), MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, false),
            false
        );
        // Containing existing
        Database.SaveResult rAround = Database.insert(
            TestDataFactory.createAppointment(pat.Id, d1.Id, baseStart.addMinutes(-15), baseEnd.addMinutes(15), MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, false),
            false
        );
        // Different doctor same time -> allowed
        Database.SaveResult rDiffDoc = Database.insert(
            TestDataFactory.createAppointment(pat.Id, d2.Id, baseStart, baseEnd, MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, false),
            false
        );
        // Cancelled at same time -> allowed
        Database.SaveResult rCancelled = Database.insert(
            TestDataFactory.createAppointment(pat.Id, d1.Id, baseStart, baseEnd, MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_CANCELLED, false),
            false
        );
        // No-show at same time -> allowed
        Database.SaveResult rNoShow = Database.insert(
            TestDataFactory.createAppointment(pat.Id, d1.Id, baseStart, baseEnd, MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_NO_SHOW, false),
            false
        );
        Test.stopTest();

        Assert.isFalse(rExact.isSuccess(), 'Exact duplicate must be blocked');
        Assert.isFalse(rPartial.isSuccess(), 'Partial overlap must be blocked');
        Assert.isFalse(rInside.isSuccess(), 'Contained appointment must be blocked');
        Assert.isFalse(rAround.isSuccess(), 'Containing appointment must be blocked');
        Assert.isTrue(rDiffDoc.isSuccess(), 'Different doctor at same time must succeed');
        Assert.isTrue(rCancelled.isSuccess(), 'Cancelled appointment must not block slot');
        Assert.isTrue(rNoShow.isSuccess(), 'No-show appointment must not block slot');
    }

    @IsTest
    static void testRescheduleAndLockSimulation() {
        Doctor__c d1 = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'AMED-001' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'AMRN-001' LIMIT 1];

        Datetime t1 = Datetime.newInstance(Date.today().addDays(3), Time.newInstance(9, 0, 0, 0));
        Appointment__c a1 = TestDataFactory.createAppointment(pat.Id, d1.Id, t1, t1.addMinutes(30), MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, true);
        Appointment__c a2 = TestDataFactory.createAppointment(pat.Id, d1.Id, t1.addMinutes(60), t1.addMinutes(90), MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, true);

        Test.startTest();
        // Unrelated field update -> allowed
        a1.Reason_for_Visit__c = 'Routine check';
        Database.SaveResult rUnrelated = Database.update(a1, false);

        // Reschedule a2 into a1 -> blocked
        a2.Start__c = t1;
        a2.End__c = t1.addMinutes(30);
        Database.SaveResult rConflict = Database.update(a2, false);

        // Simulate UNABLE_TO_LOCK_ROW
        AppointmentBookingService.simulateLockError = true;
        Database.SaveResult rLock = Database.insert(
            TestDataFactory.createAppointment(pat.Id, d1.Id, t1.addHours(4), t1.addHours(5), MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, false),
            false
        );
        AppointmentBookingService.simulateLockError = false;
        Test.stopTest();

        Assert.isTrue(rUnrelated.isSuccess(), 'Unrelated field update must succeed');
        Assert.isFalse(rConflict.isSuccess(), 'Rescheduling into conflicting slot must fail');
        Assert.isFalse(rLock.isSuccess(), 'Simulated lock failure must surface retryable error');
    }

    @IsTest
    static void testBulk200Appointments() {
        Doctor__c d1 = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'AMED-001' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'AMRN-001' LIMIT 1];

        List<Appointment__c> bulkList = new List<Appointment__c>();
        Datetime base = Datetime.newInstance(Date.today().addDays(5), Time.newInstance(0, 0, 0, 0));
        for (Integer i = 0; i < 200; i++) {
            Datetime s = base.addMinutes(i * 30);
            bulkList.add(TestDataFactory.createAppointment(pat.Id, d1.Id, s, s.addMinutes(30), MediBookConstants.APPT_TYPE_FOLLOW_UP, MediBookConstants.APPT_STATUS_BOOKED, false));
        }

        Test.startTest();
        insert bulkList;
        for (Appointment__c a : bulkList) {
            a.Reason_for_Visit__c = 'Bulk note';
        }
        update bulkList;
        Test.stopTest();

        Integer count = [SELECT COUNT() FROM Appointment__c WHERE Doctor__c = :d1.Id];
        Assert.areEqual(200, count, 'All 200 non-overlapping appointments should insert and update cleanly');
    }

    @IsTest
    static void testCrossOwnerOverlapBlockedUnderPrivateOwd() {
        User adminUser = [SELECT Id, TimeZoneSidKey FROM User WHERE Id = :UserInfo.getUserId()];
        String suffix = String.valueOf(Crypto.getRandomInteger()).replace('-', '').left(6);
        User recA = TestDataFactory.createPlatformTestUser('ra' + suffix, false);
        recA.TimeZoneSidKey = adminUser.TimeZoneSidKey;
        insert recA;
        User recB = TestDataFactory.createPlatformTestUser('rb' + suffix, false);
        recB.TimeZoneSidKey = adminUser.TimeZoneSidKey;
        insert recB;
        PermissionSet recPs = [SELECT Id FROM PermissionSet WHERE Name = 'MediBook_Receptionist' LIMIT 1];
        insert new List<PermissionSetAssignment>{
            new PermissionSetAssignment(AssigneeId = recA.Id, PermissionSetId = recPs.Id),
            new PermissionSetAssignment(AssigneeId = recB.Id, PermissionSetId = recPs.Id)
        };

        Doctor__c d1 = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'AMED-001' LIMIT 1];
        Contact patA = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'AMRN-001' LIMIT 1];
        Contact patB = TestDataFactory.createPatient('AMRN-002', 'ApptPatientB', '9222222223', Date.newInstance(1993, 6, 15), false);
        patB.OwnerId = recB.Id;
        Datetime slotStart = Datetime.newInstance(Date.today().addDays(4), Time.newInstance(10, 0, 0, 0));

        System.runAs(adminUser) {
            insert patB;
            Appointment__c ownedByA = TestDataFactory.createAppointment(
                patA.Id, d1.Id, slotStart, slotStart.addMinutes(30),
                MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, false
            );
            ownedByA.OwnerId = recA.Id;
            insert ownedByA;
        }

        Integer visibleToB = 0;
        Database.SaveResult overlapResult;
        Database.SaveResult nonOverlapResult;

        Test.startTest();
        System.runAs(recB) {
            visibleToB = [SELECT COUNT() FROM Appointment__c WHERE Doctor__c = :d1.Id WITH USER_MODE];
            overlapResult = Database.insert(
                TestDataFactory.createAppointment(
                    patB.Id, d1.Id, slotStart, slotStart.addMinutes(30),
                    MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, false
                ),
                false
            );
            nonOverlapResult = Database.insert(
                TestDataFactory.createAppointment(
                    patB.Id, d1.Id, slotStart.addMinutes(60), slotStart.addMinutes(90),
                    MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, false
                ),
                false
            );
        }
        Test.stopTest();

        Assert.areEqual(0, visibleToB, 'Under Private OWD, Receptionist B must not see Receptionist A appointment');
        Assert.isFalse(overlapResult.isSuccess(), 'SEC-AUD-01: cross-owner overlapping appointment must be blocked');
        Assert.isTrue(
            overlapResult.getErrors()[0].getMessage().contains(AppointmentBookingService.CONFLICT_ERROR),
            'Error must be conflict error, not access error'
        );
        Assert.isTrue(nonOverlapResult.isSuccess(), 'Non-overlapping slot for Receptionist B must succeed');
    }
}
