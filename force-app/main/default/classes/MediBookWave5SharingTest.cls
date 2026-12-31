@IsTest
private class MediBookWave5SharingTest {
    @TestSetup
    static void setupData() {
        User adminUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        String sfx = String.valueOf(Crypto.getRandomInteger()).replace('-', '').left(4);

        User h1RecA = TestDataFactory.createPlatformTestUser('r1a' + sfx, true);
        User h1RecB = TestDataFactory.createPlatformTestUser('r1b' + sfx, true);
        User h2Rec = TestDataFactory.createPlatformTestUser('r2a' + sfx, true);
        User h1BillA = TestDataFactory.createPlatformTestUser('b1a' + sfx, true);
        User h1BillB = TestDataFactory.createPlatformTestUser('b1b' + sfx, true);
        User h2Bill = TestDataFactory.createPlatformTestUser('b2a' + sfx, true);

        PermissionSet recPs = [SELECT Id FROM PermissionSet WHERE Name = 'MediBook_Receptionist' LIMIT 1];
        PermissionSet billPs = [SELECT Id FROM PermissionSet WHERE Name = 'MediBook_Billing_Staff' LIMIT 1];

        insert new List<PermissionSetAssignment>{
            new PermissionSetAssignment(AssigneeId = h1RecA.Id, PermissionSetId = recPs.Id),
            new PermissionSetAssignment(AssigneeId = h1RecB.Id, PermissionSetId = recPs.Id),
            new PermissionSetAssignment(AssigneeId = h2Rec.Id, PermissionSetId = recPs.Id),
            new PermissionSetAssignment(AssigneeId = h1BillA.Id, PermissionSetId = billPs.Id),
            new PermissionSetAssignment(AssigneeId = h1BillB.Id, PermissionSetId = billPs.Id),
            new PermissionSetAssignment(AssigneeId = h2Bill.Id, PermissionSetId = billPs.Id)
        };

        Map<String, Id> grpMap = new Map<String, Id>();
        for (Group g : [
            SELECT Id, DeveloperName
            FROM Group
            WHERE DeveloperName IN (
                'MediBook_H1_Reception', 'MediBook_H2_Reception',
                'MediBook_H1_Billing', 'MediBook_H2_Billing'
            )
        ]) {
            grpMap.put(g.DeveloperName, g.Id);
        }

        insert new List<GroupMember>{
            new GroupMember(GroupId = grpMap.get('MediBook_H1_Reception'), UserOrGroupId = h1RecA.Id),
            new GroupMember(GroupId = grpMap.get('MediBook_H1_Reception'), UserOrGroupId = h1RecB.Id),
            new GroupMember(GroupId = grpMap.get('MediBook_H2_Reception'), UserOrGroupId = h2Rec.Id),
            new GroupMember(GroupId = grpMap.get('MediBook_H1_Billing'), UserOrGroupId = h1BillA.Id),
            new GroupMember(GroupId = grpMap.get('MediBook_H1_Billing'), UserOrGroupId = h1BillB.Id),
            new GroupMember(GroupId = grpMap.get('MediBook_H2_Billing'), UserOrGroupId = h2Bill.Id)
        };

        System.runAs(adminUser) {
            Hospital__c h1 = TestDataFactory.createHospital('W5-H1', 'Wave5 Eastern', true);
            Hospital__c h2 = TestDataFactory.createHospital('W5-H2', 'Wave5 City', true);
            Department__c d1 = TestDataFactory.createDepartment(h1.Id, 'W5-D1', 'Wave5 Dept 1', true);
            Department__c d2 = TestDataFactory.createDepartment(h2.Id, 'W5-D2', 'Wave5 Dept 2', true);
            Doctor__c doc1 = TestDataFactory.createDoctor(d1.Id, 'W5-DOC1', 'Dr. W5 One', true);
            Doctor__c doc2 = TestDataFactory.createDoctor(d2.Id, 'W5-DOC2', 'Dr. W5 Two', true);

            Contact p1 = TestDataFactory.createPatient('W5-MRN1', 'W5PatOne', '9333333331', Date.newInstance(1991, 1, 1), false);
            p1.OwnerId = h1RecA.Id;
            insert p1;

            Contact p2 = TestDataFactory.createPatient('W5-MRN2', 'W5PatTwo', '9333333332', Date.newInstance(1992, 2, 2), false);
            p2.OwnerId = h2Rec.Id;
            insert p2;

            Datetime t1 = Datetime.newInstance(Date.today().addDays(2), Time.newInstance(10, 0, 0, 0));
            Appointment__c a1 = TestDataFactory.createAppointment(
                p1.Id, doc1.Id, t1, t1.addMinutes(30),
                MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_COMPLETED, false
            );
            a1.OwnerId = h1RecA.Id;
            insert a1;

            Appointment__c a2 = TestDataFactory.createAppointment(
                p2.Id, doc2.Id, t1, t1.addMinutes(30),
                MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_COMPLETED, false
            );
            a2.OwnerId = h2Rec.Id;
            insert a2;

            Invoice__c inv1 = TestDataFactory.createInvoice(p1.Id, a1.Id, null, MediBookConstants.INVOICE_STATUS_DRAFT, false);
            inv1.OwnerId = h1BillA.Id;
            insert inv1;

            Invoice__c inv2 = TestDataFactory.createInvoice(p2.Id, a2.Id, null, MediBookConstants.INVOICE_STATUS_DRAFT, false);
            inv2.OwnerId = h2Bill.Id;
            insert inv2;

            Payment__c pay1 = TestDataFactory.createPayment(inv1.Id, p1.Id, 'W5-PAY-1', 500, 'UPI', null, false);
            pay1.OwnerId = h1BillA.Id;
            insert pay1;

            Payment__c pay2 = TestDataFactory.createPayment(inv2.Id, p2.Id, 'W5-PAY-2', 600, 'Card', null, false);
            pay2.OwnerId = h2Bill.Id;
            insert pay2;

            insert new Consultation_Note__c(Appointment__c = a1.Id, Diagnosis__c = 'Private clinical dx');
        }
    }

    private static User getByPrefix(String pfx) {
        String likePat = 'mbdoc.' + pfx + '%';
        return [SELECT Id FROM User WHERE Email LIKE :likePat LIMIT 1];
    }

    @IsTest
    static void testReceptionistAndBillingHospitalIsolation() {
        User h1RecB = getByPrefix('r1b');
        User h2Rec = getByPrefix('r2a');
        User h1BillB = getByPrefix('b1b');
        User h2Bill = getByPrefix('b2a');

        Appointment__c a1 = [SELECT Id FROM Appointment__c WHERE Patient__r.Medical_Record_Number__c = 'W5-MRN1' LIMIT 1];
        Appointment__c a2 = [SELECT Id FROM Appointment__c WHERE Patient__r.Medical_Record_Number__c = 'W5-MRN2' LIMIT 1];
        Invoice__c inv1 = [SELECT Id FROM Invoice__c WHERE Appointment__c = :a1.Id LIMIT 1];
        Payment__c pay1 = [SELECT Id FROM Payment__c WHERE Invoice__c = :inv1.Id LIMIT 1];

        // H1 Receptionist B sees & edits H1 Appointment; blocked from H2 Appointment and Consultation Notes
        UserRecordAccess recBOnA1 = [SELECT RecordId, HasReadAccess, HasEditAccess FROM UserRecordAccess WHERE UserId = :h1RecB.Id AND RecordId = :a1.Id];
        UserRecordAccess recBOnA2 = [SELECT RecordId, HasReadAccess FROM UserRecordAccess WHERE UserId = :h1RecB.Id AND RecordId = :a2.Id];
        Assert.isTrue(recBOnA1.HasReadAccess && recBOnA1.HasEditAccess, 'H1 Receptionist B must have Read/Edit on H1 Receptionist A Appointment');
        Assert.isFalse(recBOnA2.HasReadAccess, 'H1 Receptionist B must NOT see H2 Appointment');

        Boolean recBlockedNotes = false;
        System.runAs(h1RecB) {
            try {
                MediBookSecurityUtil.ensureReadable(Consultation_Note__c.SObjectType);
            } catch (MediBookException ex) {
                recBlockedNotes = true;
            }
        }
        Assert.isTrue(recBlockedNotes, 'Receptionist must remain blocked from Consultation_Note__c');

        // H2 Receptionist blocked from H1 Appointment
        UserRecordAccess h2RecOnA1 = [SELECT RecordId, HasReadAccess FROM UserRecordAccess WHERE UserId = :h2Rec.Id AND RecordId = :a1.Id];
        Assert.isFalse(h2RecOnA1.HasReadAccess, 'H2 Receptionist must NOT see H1 Appointment');

        // H1 Billing B has Read-only on H1 Appointment, Read/Edit on H1 Invoice & Payment
        UserRecordAccess billBOnA1 = [SELECT RecordId, HasReadAccess, HasEditAccess FROM UserRecordAccess WHERE UserId = :h1BillB.Id AND RecordId = :a1.Id];
        UserRecordAccess billBOnInv1 = [SELECT RecordId, HasReadAccess, HasEditAccess FROM UserRecordAccess WHERE UserId = :h1BillB.Id AND RecordId = :inv1.Id];
        UserRecordAccess billBOnPay1 = [SELECT RecordId, HasReadAccess, HasEditAccess FROM UserRecordAccess WHERE UserId = :h1BillB.Id AND RecordId = :pay1.Id];
        Assert.isTrue(billBOnA1.HasReadAccess && !billBOnA1.HasEditAccess, 'H1 Billing B must have Read-only on H1 Appointment');
        Assert.isTrue(billBOnInv1.HasReadAccess && billBOnInv1.HasEditAccess, 'H1 Billing B must have Read/Edit on H1 Invoice');
        Assert.isTrue(billBOnPay1.HasReadAccess && billBOnPay1.HasEditAccess, 'H1 Billing B must have Read/Edit on H1 Payment');

        // H2 Billing blocked from H1 Invoice, Payment & Appointment
        UserRecordAccess h2BillOnInv1 = [SELECT RecordId, HasReadAccess FROM UserRecordAccess WHERE UserId = :h2Bill.Id AND RecordId = :inv1.Id];
        UserRecordAccess h2BillOnPay1 = [SELECT RecordId, HasReadAccess FROM UserRecordAccess WHERE UserId = :h2Bill.Id AND RecordId = :pay1.Id];
        UserRecordAccess h2BillOnA1 = [SELECT RecordId, HasReadAccess FROM UserRecordAccess WHERE UserId = :h2Bill.Id AND RecordId = :a1.Id];
        Assert.isFalse(h2BillOnInv1.HasReadAccess, 'H2 Billing must NOT see H1 Invoice');
        Assert.isFalse(h2BillOnPay1.HasReadAccess, 'H2 Billing must NOT see H1 Payment');
        Assert.isFalse(h2BillOnA1.HasReadAccess, 'H2 Billing must NOT see H1 Appointment');

        Boolean billBlockedNotes = false;
        System.runAs(h1BillB) {
            try {
                MediBookSecurityUtil.ensureReadable(Consultation_Note__c.SObjectType);
            } catch (MediBookException ex) {
                billBlockedNotes = true;
            }
        }
        Assert.isTrue(billBlockedNotes, 'Billing Staff must remain blocked from Consultation_Note__c');
    }

    @IsTest
    static void testBillingInvoiceLineInheritanceBulkAndSecurityBoundaries() {
        User adminUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        User h1BillA = getByPrefix('b1a');
        User h1BillB = getByPrefix('b1b');
        User h2Bill = getByPrefix('b2a');
        Contact p1 = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'W5-MRN1' LIMIT 1];
        Appointment__c a1 = [SELECT Id FROM Appointment__c WHERE Patient__r.Medical_Record_Number__c = 'W5-MRN1' LIMIT 1];
        Invoice__c inv1 = [SELECT Id FROM Invoice__c WHERE Appointment__c = :a1.Id LIMIT 1];

        Invoice_Line__c line1;
        Invoice__c adminOwnedInv;
        System.runAs(adminUser) {
            line1 = TestDataFactory.createInvoiceLine(inv1.Id, null, 'Consultation Fee', 1, 500, true);

            // Admin-owned invoice must NOT auto-share to H1 or H2 Billing under Option 1 owner-based rules
            adminOwnedInv = TestDataFactory.createInvoice(p1.Id, a1.Id, null, MediBookConstants.INVOICE_STATUS_DRAFT, true);

            // Bulk 20 H1 Invoices owned by H1 Billing A
            List<Invoice__c> bulkH1 = new List<Invoice__c>();
            for (Integer i = 0; i < 20; i++) {
                Invoice__c bi = TestDataFactory.createInvoice(p1.Id, a1.Id, null, MediBookConstants.INVOICE_STATUS_DRAFT, false);
                bi.OwnerId = h1BillA.Id;
                bulkH1.add(bi);
            }
            insert bulkH1;
        }

        // Invoice_Line__c inherits parent Invoice__c access (ControlledByParent)
        UserRecordAccess h1LineAcc = [SELECT RecordId, HasReadAccess, HasEditAccess FROM UserRecordAccess WHERE UserId = :h1BillB.Id AND RecordId = :line1.Id];
        UserRecordAccess h2LineAcc = [SELECT RecordId, HasReadAccess FROM UserRecordAccess WHERE UserId = :h2Bill.Id AND RecordId = :line1.Id];
        Assert.isTrue(h1LineAcc.HasReadAccess && h1LineAcc.HasEditAccess, 'H1 Billing B must inherit Read/Edit on H1 Invoice_Line__c');
        Assert.isFalse(h2LineAcc.HasReadAccess, 'H2 Billing must NOT see H1 Invoice_Line__c');

        // Admin-owned invoice is NOT shared via owner-based hospital rules
        UserRecordAccess h1AdminInv = [SELECT RecordId, HasReadAccess FROM UserRecordAccess WHERE UserId = :h1BillB.Id AND RecordId = :adminOwnedInv.Id];
        UserRecordAccess h2AdminInv = [SELECT RecordId, HasReadAccess FROM UserRecordAccess WHERE UserId = :h2Bill.Id AND RecordId = :adminOwnedInv.Id];
        Assert.isFalse(h1AdminInv.HasReadAccess, 'Admin-owned Invoice must not auto-share to H1 Billing under Option 1');
        Assert.isFalse(h2AdminInv.HasReadAccess, 'Admin-owned Invoice must not auto-share to H2 Billing under Option 1');

        // Bulk isolation + Contact.Allergies__c FLS + Doctor_Schedule__c CRUD blocks
        Integer h1SeesInvoices = 0, h2SeesH1Bulk = 0;
        Boolean schedBlocked = false, allergiesReadable = false;
        System.runAs(h1BillB) {
            h1SeesInvoices = [SELECT COUNT() FROM Invoice__c WHERE Appointment__c = :a1.Id WITH USER_MODE];
            allergiesReadable = Contact.Allergies__c.getDescribe().isAccessible();
            try {
                MediBookSecurityUtil.ensureReadable(Doctor_Schedule__c.SObjectType);
            } catch (MediBookException ex) {
                schedBlocked = true;
            }
        }
        System.runAs(h2Bill) {
            h2SeesH1Bulk = [SELECT COUNT() FROM Invoice__c WHERE Appointment__c = :a1.Id WITH USER_MODE];
        }
        Assert.areEqual(21, h1SeesInvoices, 'H1 Billing B must see inv1 + 20 bulk H1 invoices (not admin-owned)');
        Assert.areEqual(0, h2SeesH1Bulk, 'H2 Billing must see 0 H1 invoices');
        Assert.isFalse(allergiesReadable, 'Billing Staff must NOT have FLS access to Contact.Allergies__c');
        Assert.isTrue(schedBlocked, 'Billing Staff must NOT have CRUD access to Doctor_Schedule__c');
    }
}
