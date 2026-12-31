@IsTest
private class SlotServiceTest {
    @TestSetup
    static void setupData() {
        Hospital__c h = TestDataFactory.createHospital('SHOSP-01', 'Slot Test Hospital', true);
        Department__c d = TestDataFactory.createDepartment(h.Id, 'SDEPT-01', 'Slot Dept', true);
        Doctor__c doc = TestDataFactory.createDoctor(d.Id, 'SMED-001', 'Dr. Slot One', true);
        Doctor__c noSchedDoc = TestDataFactory.createDoctor(d.Id, 'SMED-002', 'Dr. No Schedule', true);

        Date tomorrow = Date.today().addDays(1);
        String tomorrowDay = Datetime.newInstance(tomorrow, Time.newInstance(12, 0, 0, 0)).format('EEEE');
        TestDataFactory.createSchedule(
            doc.Id,
            'SSCH-001',
            tomorrowDay,
            Time.newInstance(9, 0, 0, 0),
            Time.newInstance(18, 0, 0, 0),
            Time.newInstance(13, 0, 0, 0),
            Time.newInstance(14, 0, 0, 0),
            true
        );

        Contact pat = TestDataFactory.createPatient('SMRN-001', 'SlotPatient', '9111111111', Date.newInstance(1992, 5, 1), true);
        // Book 10:00-10:30 slot tomorrow
        Datetime bookedStart = Datetime.newInstance(tomorrow, Time.newInstance(10, 0, 0, 0));
        TestDataFactory.createAppointment(
            pat.Id,
            doc.Id,
            bookedStart,
            bookedStart.addMinutes(30),
            MediBookConstants.APPT_TYPE_NEW,
            MediBookConstants.APPT_STATUS_BOOKED,
            true
        );
        // Ensure noSchedDoc is active and distinct
        Assert.isNotNull(noSchedDoc.Id, 'No-schedule doctor must exist');
    }

    @IsTest
    static void testValidSlotsExcludeBreakAndBooking() {
        Doctor__c doc = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'SMED-001' LIMIT 1];
        Date tomorrow = Date.today().addDays(1);

        Test.startTest();
        List<SlotService.SlotOption> slots = SlotService.getAvailableSlots(doc.Id, tomorrow, MediBookConstants.APPT_TYPE_NEW);
        Test.stopTest();

        // 9 hours = 18 slots of 30m; minus 2 break slots (13:00-14:00) minus 1 booked (10:00-10:30) = 15
        Assert.areEqual(15, slots.size(), 'Should return 15 slots after excluding 1hr break and 1 booked slot');

        Set<String> periods = new Set<String>();
        Datetime breakStart = Datetime.newInstance(tomorrow, Time.newInstance(13, 0, 0, 0));
        Datetime bookedStart = Datetime.newInstance(tomorrow, Time.newInstance(10, 0, 0, 0));
        for (SlotService.SlotOption opt : slots) {
            periods.add(opt.period);
            Assert.isTrue(opt.slotStart != breakStart, 'Break slot 13:00 must be excluded');
            Assert.isTrue(opt.slotStart != bookedStart, 'Booked slot 10:00 must be excluded');
        }
        Assert.isTrue(periods.contains('Morning'), 'Should contain Morning slots');
        Assert.isTrue(periods.contains('Afternoon'), 'Should contain Afternoon slots');
        Assert.isTrue(periods.contains('Evening'), 'Should contain Evening slots');
    }

    @IsTest
    static void testNoScheduleAndHorizonLimits() {
        Doctor__c noSchedDoc = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'SMED-002' LIMIT 1];
        Date tomorrow = Date.today().addDays(1);

        Test.startTest();
        Assert.areEqual(0, SlotService.getAvailableSlots(noSchedDoc.Id, tomorrow, MediBookConstants.APPT_TYPE_NEW).size(), 'Doctor without schedule returns empty');
        Assert.areEqual(0, SlotService.getAvailableSlots(null, tomorrow, MediBookConstants.APPT_TYPE_NEW).size(), 'Null doctorId returns empty');
        Assert.areEqual(0, SlotService.getAvailableSlots(noSchedDoc.Id, null, MediBookConstants.APPT_TYPE_NEW).size(), 'Null date returns empty');
        Assert.areEqual(0, SlotService.getAvailableSlots(noSchedDoc.Id, Date.today().addDays(-1), MediBookConstants.APPT_TYPE_NEW).size(), 'Past date returns empty');
        Assert.areEqual(0, SlotService.getAvailableSlots(noSchedDoc.Id, Date.today().addDays(31), MediBookConstants.APPT_TYPE_NEW).size(), 'Beyond 30 days returns empty');
        Test.stopTest();
    }

    @IsTest
    static void testUnsupportedAppointmentTypeThrows() {
        Doctor__c doc = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'SMED-001' LIMIT 1];
        Boolean threw = false;
        Test.startTest();
        try {
            SlotService.getAvailableSlots(doc.Id, Date.today().addDays(1), 'InvalidType');
        } catch (MediBookException ex) {
            threw = true;
        }
        Test.stopTest();
        Assert.isTrue(threw, 'Unsupported appointment type should throw MediBookException');
    }

    @IsTest
    static void testCrossOwnerBookingBlocksSlotWithoutPiiLeak() {
        User adminUser = [SELECT Id, TimeZoneSidKey FROM User WHERE Id = :UserInfo.getUserId()];
        String suffix = String.valueOf(Crypto.getRandomInteger()).replace('-', '').left(6);
        User recA = TestDataFactory.createPlatformTestUser('sa' + suffix, false);
        recA.TimeZoneSidKey = adminUser.TimeZoneSidKey;
        insert recA;
        User recB = TestDataFactory.createPlatformTestUser('sb' + suffix, false);
        recB.TimeZoneSidKey = adminUser.TimeZoneSidKey;
        insert recB;
        PermissionSet recPs = [SELECT Id FROM PermissionSet WHERE Name = 'MediBook_Receptionist' LIMIT 1];
        insert new List<PermissionSetAssignment>{
            new PermissionSetAssignment(AssigneeId = recA.Id, PermissionSetId = recPs.Id),
            new PermissionSetAssignment(AssigneeId = recB.Id, PermissionSetId = recPs.Id)
        };

        Doctor__c doc = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'SMED-001' LIMIT 1];
        Doctor__c otherDoc = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'SMED-002' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'SMRN-001' LIMIT 1];
        Date tomorrow = Date.today().addDays(1);
        Datetime crossBooked = Datetime.newInstance(tomorrow, Time.newInstance(11, 0, 0, 0));
        Datetime cancelledSlot = Datetime.newInstance(tomorrow, Time.newInstance(11, 30, 0, 0));
        Datetime otherDocSlot = Datetime.newInstance(tomorrow, Time.newInstance(12, 0, 0, 0));

        System.runAs(adminUser) {
            Appointment__c aBooked = TestDataFactory.createAppointment(
                pat.Id, doc.Id, crossBooked, crossBooked.addMinutes(30),
                MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, false
            );
            aBooked.OwnerId = recA.Id;
            insert aBooked;

            Appointment__c aCancelled = TestDataFactory.createAppointment(
                pat.Id, doc.Id, cancelledSlot, cancelledSlot.addMinutes(30),
                MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_CANCELLED, false
            );
            aCancelled.OwnerId = recA.Id;
            insert aCancelled;

            // Different doctor appointment at 12:00 must not block doc
            Appointment__c aOtherDoc = TestDataFactory.createAppointment(
                pat.Id, otherDoc.Id, otherDocSlot, otherDocSlot.addMinutes(30),
                MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, false
            );
            aOtherDoc.OwnerId = recA.Id;
            insert aOtherDoc;
        }

        Integer visibleToB = 0;
        List<SlotService.SlotOption> slotsForB;
        Test.startTest();
        System.runAs(recB) {
            visibleToB = [SELECT COUNT() FROM Appointment__c WHERE Doctor__c = :doc.Id WITH USER_MODE];
            slotsForB = SlotService.getAvailableSlots(doc.Id, tomorrow, MediBookConstants.APPT_TYPE_NEW);
        }
        Test.stopTest();

        Assert.areEqual(0, visibleToB, 'Under Private OWD, Receptionist B must not see Receptionist A appointments');

        Boolean foundCrossBooked = false;
        Boolean foundCancelled = false;
        Boolean foundOtherDocSlot = false;
        for (SlotService.SlotOption opt : slotsForB) {
            if (opt.slotStart == crossBooked) foundCrossBooked = true;
            if (opt.slotStart == cancelledSlot) foundCancelled = true;
            if (opt.slotStart == otherDocSlot) foundOtherDocSlot = true;
        }
        Assert.isFalse(foundCrossBooked, 'SEC-AUD-02: cross-owner Booked slot (11:00) must be excluded');
        Assert.isTrue(foundCancelled, 'Cancelled slot (11:30) must remain available');
        Assert.isTrue(foundOtherDocSlot, 'Other doctor appointment (12:00) must not block slot');

        String serialized = JSON.serialize(slotsForB);
        Assert.isFalse(serialized.contains('SlotPatient'), 'SlotOption payload must not expose patient name');
        Assert.isFalse(serialized.contains('SMRN-001'), 'SlotOption payload must not expose patient MRN');
        Assert.isFalse(serialized.contains('Patient__c'), 'SlotOption payload must not expose Patient__c');
    }
}
