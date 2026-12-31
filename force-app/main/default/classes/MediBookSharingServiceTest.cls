@IsTest
private class MediBookSharingServiceTest {
    @TestSetup
    static void setupData() {
        User adminUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        String suffix = String.valueOf(Crypto.getRandomInteger()).replace('-', '').left(5);

        User docUserA = TestDataFactory.createPlatformTestUser('da' + suffix, true);
        User docUserB = TestDataFactory.createPlatformTestUser('db' + suffix, true);
        User billUser = TestDataFactory.createPlatformTestUser('bl' + suffix, true);

        PermissionSet docPs = [SELECT Id FROM PermissionSet WHERE Name = 'MediBook_Doctor' LIMIT 1];
        PermissionSet billPs = [SELECT Id FROM PermissionSet WHERE Name = 'MediBook_Billing_Staff' LIMIT 1];
        insert new List<PermissionSetAssignment>{
            new PermissionSetAssignment(AssigneeId = docUserA.Id, PermissionSetId = docPs.Id),
            new PermissionSetAssignment(AssigneeId = docUserB.Id, PermissionSetId = docPs.Id),
            new PermissionSetAssignment(AssigneeId = billUser.Id, PermissionSetId = billPs.Id)
        };

        System.runAs(adminUser) {
            Hospital__c h1 = TestDataFactory.createHospital('SH-H1', 'Sharing Hosp 1', true);
            Hospital__c h2 = TestDataFactory.createHospital('SH-H2', 'Sharing Hosp 2', true);
            Department__c d1 = TestDataFactory.createDepartment(h1.Id, 'SH-D1', 'Sharing Dept 1', true);
            Department__c d2 = TestDataFactory.createDepartment(h2.Id, 'SH-D2', 'Sharing Dept 2', true);

            Doctor__c docA = TestDataFactory.createDoctor(d1.Id, 'SH-DOC-A', 'Dr. Share A', false);
            docA.User__c = docUserA.Id;
            insert docA;

            Doctor__c docB = TestDataFactory.createDoctor(d2.Id, 'SH-DOC-B', 'Dr. Share B', false);
            docB.User__c = docUserB.Id;
            insert docB;

            // Unmapped doctor
            TestDataFactory.createDoctor(d1.Id, 'SH-DOC-U', 'Dr. Unmapped', true);

            TestDataFactory.createPatient('SH-MRN-1', 'SharePat', '9444444444', Date.newInstance(1990, 1, 1), true);
        }
    }

    private static User getUserByPrefix(String prefix) {
        String likePat = 'mbdoc.' + prefix + '%';
        return [SELECT Id FROM User WHERE Email LIKE :likePat LIMIT 1];
    }

    @IsTest
    static void testAppointmentAndNoteAccessIsolationAndReassignment() {
        User docUserA = getUserByPrefix('da');
        User docUserB = getUserByPrefix('db');
        User billUser = getUserByPrefix('bl');
        Doctor__c docA = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'SH-DOC-A' LIMIT 1];
        Doctor__c docB = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'SH-DOC-B' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'SH-MRN-1' LIMIT 1];

        Datetime t1 = Datetime.newInstance(Date.today().addDays(2), Time.newInstance(10, 0, 0, 0));
        Appointment__c appt = TestDataFactory.createAppointment(
            pat.Id, docA.Id, t1, t1.addMinutes(30),
            MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, true
        );
        Consultation_Note__c note = new Consultation_Note__c(
            Appointment__c = appt.Id,
            Diagnosis__c = 'Routine checkup',
            Clinical_Notes__c = 'Confidential note'
        );
        insert note;

        // Positive access for Doctor A via UserRecordAccess + SOQL
        UserRecordAccess accA = [
            SELECT RecordId, HasReadAccess, HasEditAccess
            FROM UserRecordAccess
            WHERE UserId = :docUserA.Id AND RecordId = :appt.Id
        ];
        Assert.isTrue(accA.HasReadAccess && accA.HasEditAccess, 'Doctor A must have Read/Edit on assigned Appointment');

        Integer apptVisibleA = 0, apptVisibleB = 0, noteVisibleA = 0, noteVisibleB = 0;
        System.runAs(docUserA) {
            apptVisibleA = [SELECT COUNT() FROM Appointment__c WHERE Id = :appt.Id WITH USER_MODE];
            noteVisibleA = [SELECT COUNT() FROM Consultation_Note__c WHERE Id = :note.Id WITH USER_MODE];
        }
        System.runAs(docUserB) {
            apptVisibleB = [SELECT COUNT() FROM Appointment__c WHERE Id = :appt.Id WITH USER_MODE];
            noteVisibleB = [SELECT COUNT() FROM Consultation_Note__c WHERE Id = :note.Id WITH USER_MODE];
        }
        Assert.areEqual(1, apptVisibleA, 'Doctor A must see assigned Appointment');
        Assert.areEqual(1, noteVisibleA, 'Doctor A must see linked Consultation Note');
        Assert.areEqual(0, apptVisibleB, 'Doctor B (Hospital 2) must NOT see Doctor A Appointment (Hospital 1)');
        Assert.areEqual(0, noteVisibleB, 'Doctor B must NOT see Doctor A Consultation Note');

        // Billing Staff must NOT access Consultation Note
        Boolean billingBlocked = false;
        System.runAs(billUser) {
            try {
                MediBookSecurityUtil.ensureReadable(Consultation_Note__c.SObjectType);
            } catch (MediBookException ex) {
                billingBlocked = true;
            }
        }
        Assert.isTrue(billingBlocked, 'Billing Staff must be blocked from Consultation_Note__c');

        // Reassign Appointment from Doctor A -> Doctor B (cascades to Consultation Note)
        Test.startTest();
        appt.Doctor__c = docB.Id;
        update appt;
        Test.stopTest();

        System.runAs(docUserA) {
            apptVisibleA = [SELECT COUNT() FROM Appointment__c WHERE Id = :appt.Id WITH USER_MODE];
            noteVisibleA = [SELECT COUNT() FROM Consultation_Note__c WHERE Id = :note.Id WITH USER_MODE];
        }
        System.runAs(docUserB) {
            apptVisibleB = [SELECT COUNT() FROM Appointment__c WHERE Id = :appt.Id WITH USER_MODE];
            noteVisibleB = [SELECT COUNT() FROM Consultation_Note__c WHERE Id = :note.Id WITH USER_MODE];
        }
        Assert.areEqual(0, apptVisibleA, 'Doctor A must lose Appointment access after reassignment');
        Assert.areEqual(0, noteVisibleA, 'Doctor A must lose Note access after reassignment');
        Assert.areEqual(1, apptVisibleB, 'Doctor B must gain Appointment access after reassignment');
        Assert.areEqual(1, noteVisibleB, 'Doctor B must gain Note access after reassignment');
    }

    @IsTest
    static void testAppointmentDeleteCleansNoteShareAndUndeleteRestores() {
        User docUserA = getUserByPrefix('da');
        Doctor__c docA = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'SH-DOC-A' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'SH-MRN-1' LIMIT 1];

        Datetime t1 = Datetime.newInstance(Date.today().addDays(3), Time.newInstance(11, 0, 0, 0));
        Appointment__c appt = TestDataFactory.createAppointment(
            pat.Id, docA.Id, t1, t1.addMinutes(30),
            MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, true
        );
        Consultation_Note__c note = new Consultation_Note__c(
            Appointment__c = appt.Id,
            Diagnosis__c = 'Follow-up'
        );
        insert note;

        Test.startTest();
        delete appt;
        Integer orphanShares = [
            SELECT COUNT()
            FROM Consultation_Note__Share
            WHERE ParentId = :note.Id
              AND RowCause = :MediBookSharingService.ROW_CAUSE_ASSIGNED_DOCTOR
        ];

        undelete appt;
        Integer restoredApptShares = [
            SELECT COUNT()
            FROM Appointment__Share
            WHERE ParentId = :appt.Id
              AND UserOrGroupId = :docUserA.Id
              AND RowCause = :MediBookSharingService.ROW_CAUSE_ASSIGNED_DOCTOR
        ];
        Test.stopTest();

        Assert.areEqual(0, orphanShares, 'Deleting Appointment must clean stale Assigned_Doctor__c note share after SetNull');
        Assert.areEqual(1, restoredApptShares, 'Undeleting Appointment must restore Assigned_Doctor__c share');
    }

    @IsTest
    static void testDoctorUnmappingOwnerSkipAndNoteClear() {
        User docUserA = getUserByPrefix('da');
        Doctor__c docA = [SELECT Id, User__c FROM Doctor__c WHERE Medical_Registration_Number__c = 'SH-DOC-A' LIMIT 1];
        Doctor__c docUnmapped = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'SH-DOC-U' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'SH-MRN-1' LIMIT 1];

        Datetime t1 = Datetime.newInstance(Date.today().addDays(4), Time.newInstance(9, 0, 0, 0));
        Appointment__c apptUnmapped = TestDataFactory.createAppointment(
            pat.Id, docUnmapped.Id, t1, t1.addMinutes(30),
            MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, true
        );
        Integer unmappedShares = [
            SELECT COUNT()
            FROM Appointment__Share
            WHERE ParentId = :apptUnmapped.Id
              AND RowCause = :MediBookSharingService.ROW_CAUSE_ASSIGNED_DOCTOR
        ];
        Assert.areEqual(0, unmappedShares, 'Unmapped doctor must receive zero managed shares');

        // Owner == targetUser must skip redundant Edit share
        Appointment__c apptOwned = TestDataFactory.createAppointment(
            pat.Id, docA.Id, t1.addHours(2), t1.addHours(2).addMinutes(30),
            MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, false
        );
        apptOwned.OwnerId = docUserA.Id;
        insert apptOwned;
        Integer ownerShares = [
            SELECT COUNT()
            FROM Appointment__Share
            WHERE ParentId = :apptOwned.Id
              AND RowCause = :MediBookSharingService.ROW_CAUSE_ASSIGNED_DOCTOR
        ];
        Assert.areEqual(0, ownerShares, 'Must skip redundant Assigned_Doctor__c share when OwnerId == Doctor User');

        // Admin-owned appointment + note cleared -> unmapping removes shares
        Appointment__c apptA = TestDataFactory.createAppointment(
            pat.Id, docA.Id, t1.addHours(4), t1.addHours(4).addMinutes(30),
            MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, true
        );
        Consultation_Note__c noteA = new Consultation_Note__c(Appointment__c = apptA.Id, Diagnosis__c = 'Dx');
        insert noteA;

        Test.startTest();
        // Clear note appointment link
        noteA.Appointment__c = null;
        update noteA;
        Integer clearedNoteShares = [
            SELECT COUNT()
            FROM Consultation_Note__Share
            WHERE ParentId = :noteA.Id
              AND RowCause = :MediBookSharingService.ROW_CAUSE_ASSIGNED_DOCTOR
        ];

        // Unmap Doctor A -> removes Appointment share via DoctorTrigger
        docA.User__c = null;
        update docA;
        Test.stopTest();

        Integer afterUnmapShares = [
            SELECT COUNT()
            FROM Appointment__Share
            WHERE ParentId = :apptA.Id
              AND RowCause = :MediBookSharingService.ROW_CAUSE_ASSIGNED_DOCTOR
        ];
        Assert.areEqual(0, clearedNoteShares, 'Clearing Consultation_Note__c.Appointment__c must remove stale share');
        Assert.areEqual(0, afterUnmapShares, 'Unmapping Doctor__c.User__c must remove managed Appointment share');
    }

    @IsTest
    static void testInactiveDoctorUserReceivesNoShare() {
        User adminUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        User docUserA = getUserByPrefix('da');
        Doctor__c docA = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'SH-DOC-A' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'SH-MRN-1' LIMIT 1];

        System.runAs(adminUser) {
            docUserA.IsActive = false;
            update docUserA;
        }

        Datetime t1 = Datetime.newInstance(Date.today().addDays(5), Time.newInstance(10, 0, 0, 0));
        Test.startTest();
        Appointment__c appt = TestDataFactory.createAppointment(
            pat.Id, docA.Id, t1, t1.addMinutes(30),
            MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, true
        );
        Test.stopTest();

        Integer shares = [
            SELECT COUNT()
            FROM Appointment__Share
            WHERE ParentId = :appt.Id
              AND RowCause = :MediBookSharingService.ROW_CAUSE_ASSIGNED_DOCTOR
        ];
        Assert.areEqual(0, shares, 'Inactive doctor user must receive zero managed shares');
    }

    @IsTest
    static void testBulk200AndBatchIdempotency() {
        User docUserA = getUserByPrefix('da');
        Doctor__c docA = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'SH-DOC-A' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'SH-MRN-1' LIMIT 1];

        List<Appointment__c> appts = new List<Appointment__c>();
        Datetime base = Datetime.newInstance(Date.today().addDays(6), Time.newInstance(0, 0, 0, 0));
        for (Integer i = 0; i < 200; i++) {
            Datetime s = base.addMinutes(i * 30);
            appts.add(TestDataFactory.createAppointment(
                pat.Id, docA.Id, s, s.addMinutes(30),
                MediBookConstants.APPT_TYPE_FOLLOW_UP, MediBookConstants.APPT_STATUS_BOOKED, false
            ));
        }

        Test.startTest();
        insert appts;
        // Run batch recalculation (idempotent — must NOT duplicate shares)
        Database.executeBatch(new MediBookSharingRecalcBatch(new Set<Id>{ docA.Id }), 200);
        Test.stopTest();

        Integer shareCount = [
            SELECT COUNT()
            FROM Appointment__Share
            WHERE UserOrGroupId = :docUserA.Id
              AND RowCause = :MediBookSharingService.ROW_CAUSE_ASSIGNED_DOCTOR
              AND ParentId IN :appts
        ];
        Assert.areEqual(200, shareCount, 'Bulk 200 + recalc batch must yield exactly 200 unique shares');
    }

    @IsTest
    static void testOrgWideRecalcBatchCleansOrphanNotesAndPreservesManualShares() {
        User docUserA = getUserByPrefix('da');
        User docUserB = getUserByPrefix('db');
        Doctor__c docA = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'SH-DOC-A' LIMIT 1];
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'SH-MRN-1' LIMIT 1];

        Datetime t1 = Datetime.newInstance(Date.today().addDays(7), Time.newInstance(14, 0, 0, 0));
        Appointment__c appt = TestDataFactory.createAppointment(
            pat.Id, docA.Id, t1, t1.addMinutes(30),
            MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, true
        );

        // Add unrelated Manual share for Doctor B — recalc MUST preserve it
        insert new Appointment__Share(
            ParentId = appt.Id,
            UserOrGroupId = docUserB.Id,
            AccessLevel = 'Read',
            RowCause = Schema.Appointment__Share.RowCause.Manual
        );

        // Simulate an orphaned Consultation Note carrying a stale Assigned_Doctor__c share
        Consultation_Note__c orphanNote = new Consultation_Note__c(
            Appointment__c = null,
            Diagnosis__c = 'Orphaned note'
        );
        insert orphanNote;
        insert new Consultation_Note__Share(
            ParentId = orphanNote.Id,
            UserOrGroupId = docUserB.Id,
            AccessLevel = 'Edit',
            RowCause = MediBookSharingService.ROW_CAUSE_ASSIGNED_DOCTOR
        );

        // Remove Doctor A's share to prove org-wide batch recreates missing authorized shares
        delete [
            SELECT Id
            FROM Appointment__Share
            WHERE ParentId = :appt.Id
              AND UserOrGroupId = :docUserA.Id
              AND RowCause = :MediBookSharingService.ROW_CAUSE_ASSIGNED_DOCTOR
        ];

        MediBookSharingRecalcBatch batch = new MediBookSharingRecalcBatch();
        Test.startTest();
        // Exercise empty-scope guard directly
        batch.execute(null, new List<Appointment__c>());
        Database.executeBatch(batch, 200);
        Test.stopTest();

        UserRecordAccess accA = [
            SELECT RecordId, HasReadAccess, HasEditAccess
            FROM UserRecordAccess
            WHERE UserId = :docUserA.Id AND RecordId = :appt.Id
        ];
        Assert.isTrue(accA.HasReadAccess && accA.HasEditAccess, 'Org-wide batch must restore missing Assigned_Doctor__c share for Doctor A');

        Integer manualShareCount = [
            SELECT COUNT()
            FROM Appointment__Share
            WHERE ParentId = :appt.Id
              AND UserOrGroupId = :docUserB.Id
              AND RowCause = 'Manual'
        ];
        Assert.areEqual(1, manualShareCount, 'Recalc batch must preserve unrelated Manual shares');

        Integer staleOrphanShares = [
            SELECT COUNT()
            FROM Consultation_Note__Share
            WHERE ParentId = :orphanNote.Id
              AND RowCause = :MediBookSharingService.ROW_CAUSE_ASSIGNED_DOCTOR
        ];
        Assert.areEqual(0, staleOrphanShares, 'Org-wide batch finish() must delete stale Assigned_Doctor__c shares on orphaned notes');

        Integer docBSeesOrphan = 0;
        System.runAs(docUserB) {
            docBSeesOrphan = [SELECT COUNT() FROM Consultation_Note__c WHERE Id = :orphanNote.Id WITH USER_MODE];
        }
        Assert.areEqual(0, docBSeesOrphan, 'Doctor B must no longer see orphaned Consultation Note');
    }

    @IsTest
    static void testDoctorUserReassignmentSwapsAppointmentAndNoteAccess() {
        User adminUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        User docUserA = getUserByPrefix('da');
        String suffix = String.valueOf(Crypto.getRandomInteger()).replace('-', '').left(5);
        User docUserC = TestDataFactory.createPlatformTestUser('dc' + suffix, true);
        PermissionSet docPs = [SELECT Id FROM PermissionSet WHERE Name = 'MediBook_Doctor' LIMIT 1];
        insert new PermissionSetAssignment(AssigneeId = docUserC.Id, PermissionSetId = docPs.Id);

        Doctor__c docA;
        Appointment__c appt;
        Consultation_Note__c note;
        System.runAs(adminUser) {
            docA = [SELECT Id, User__c FROM Doctor__c WHERE Medical_Registration_Number__c = 'SH-DOC-A' LIMIT 1];
            Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'SH-MRN-1' LIMIT 1];
            Datetime t1 = Datetime.newInstance(Date.today().addDays(8), Time.newInstance(10, 0, 0, 0));
            appt = TestDataFactory.createAppointment(
                pat.Id, docA.Id, t1, t1.addMinutes(30),
                MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, true
            );
            note = new Consultation_Note__c(Appointment__c = appt.Id, Diagnosis__c = 'Reassign user Dx');
            insert note;
        }

        Test.startTest();
        System.runAs(adminUser) {
            docA.User__c = docUserC.Id;
            update docA;
        }
        Test.stopTest();

        UserRecordAccess accA = [SELECT RecordId, HasReadAccess FROM UserRecordAccess WHERE UserId = :docUserA.Id AND RecordId = :appt.Id];
        UserRecordAccess accC = [SELECT RecordId, HasReadAccess, HasEditAccess FROM UserRecordAccess WHERE UserId = :docUserC.Id AND RecordId = :appt.Id];
        Assert.isFalse(accA.HasReadAccess, 'Previous Doctor User A must lose Appointment access after User__c reassignment');
        Assert.isTrue(accC.HasReadAccess && accC.HasEditAccess, 'New Doctor User C must gain Read/Edit on Appointment');

        Integer noteVisibleA = 0, noteVisibleC = 0;
        System.runAs(docUserA) {
            noteVisibleA = [SELECT COUNT() FROM Consultation_Note__c WHERE Id = :note.Id WITH USER_MODE];
        }
        System.runAs(docUserC) {
            noteVisibleC = [SELECT COUNT() FROM Consultation_Note__c WHERE Id = :note.Id WITH USER_MODE];
        }
        Assert.areEqual(0, noteVisibleA, 'Previous Doctor User A must lose Note access after User__c reassignment');
        Assert.areEqual(1, noteVisibleC, 'New Doctor User C must gain Note access after User__c reassignment');
    }
}
