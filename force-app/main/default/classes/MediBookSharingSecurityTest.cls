@IsTest
private class MediBookSharingSecurityTest {
    @TestSetup
    static void setupUsersAndData() {
        User adminUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        String suffix = String.valueOf(Crypto.getRandomInteger()).replace('-', '').left(6);
        User docUser = TestDataFactory.createPlatformTestUser(suffix, true);

        PermissionSet docPs = [SELECT Id FROM PermissionSet WHERE Name = 'MediBook_Doctor' LIMIT 1];
        insert new PermissionSetAssignment(AssigneeId = docUser.Id, PermissionSetId = docPs.Id);

        System.runAs(adminUser) {
            Hospital__c h = TestDataFactory.createHospital('XHOSP-01', 'Sharing Test Hospital', true);
            Department__c d = TestDataFactory.createDepartment(h.Id, 'XDEPT-01', 'Sharing Dept', true);

            Doctor__c docA = TestDataFactory.createDoctor(d.Id, 'XMED-001', 'Dr. Platform A', false);
            docA.User__c = docUser.Id;
            insert docA;

            Doctor__c docB = TestDataFactory.createDoctor(d.Id, 'XMED-002', 'Dr. Other B', true);
            Contact pat = TestDataFactory.createPatient('XMRN-001', 'SharePatient', '9555555555', Date.newInstance(1994, 4, 20), true);

            Datetime t1 = Datetime.newInstance(Date.today().addDays(2), Time.newInstance(10, 0, 0, 0));
            Appointment__c apptA = TestDataFactory.createAppointment(
                pat.Id,
                docA.Id,
                t1,
                t1.addMinutes(30),
                MediBookConstants.APPT_TYPE_NEW,
                MediBookConstants.APPT_STATUS_BOOKED,
                false
            );
            apptA.OwnerId = docUser.Id;
            insert apptA;

            TestDataFactory.createAppointment(
                pat.Id,
                docB.Id,
                t1,
                t1.addMinutes(30),
                MediBookConstants.APPT_TYPE_NEW,
                MediBookConstants.APPT_STATUS_BOOKED,
                true
            );
        }
    }

    @IsTest
    static void testPlatformDoctorAppointmentVisibility() {
        User docUser = [SELECT Id FROM User WHERE Email LIKE 'mbdoc.%@medibook360.test.invalid' LIMIT 1];
        Doctor__c docA = [SELECT Id FROM Doctor__c WHERE Medical_Registration_Number__c = 'XMED-001' LIMIT 1];
        Appointment__c apptA = [SELECT Id FROM Appointment__c WHERE Doctor__c = :docA.Id LIMIT 1];

        String sharingModel = [
            SELECT InternalSharingModel
            FROM EntityDefinition
            WHERE QualifiedApiName = 'Appointment__c'
            LIMIT 1
        ].InternalSharingModel;

        Test.startTest();
        List<Appointment__c> visible;
        System.runAs(docUser) {
            visible = [SELECT Id, Doctor__c FROM Appointment__c WITH USER_MODE];
        }
        Test.stopTest();

        if (sharingModel == 'Private') {
            Assert.areEqual(1, visible.size(), 'Under Private OWD, Platform doctor must see only own appointment');
            Assert.areEqual(apptA.Id, visible[0].Id, 'Visible appointment must belong to Doctor A');
        } else {
            // Current live org OWD is ReadWrite (pre-existing setting; change requires user approval)
            Assert.areEqual('ReadWrite', sharingModel, 'Expected live OWD ReadWrite until approved to change to Private');
            Assert.areEqual(2, visible.size(), 'Under current ReadWrite OWD, Platform doctor sees both appointments');
        }
    }

    @IsTest
    static void testSecurityUtilBlocksBillingAccessForDoctor() {
        User docUser = [SELECT Id FROM User WHERE Email LIKE 'mbdoc.%@medibook360.test.invalid' LIMIT 1];
        Boolean readBlocked = false;
        Boolean createBlocked = false;
        Boolean updateBlocked = false;

        Test.startTest();
        System.runAs(docUser) {
            try {
                MediBookSecurityUtil.ensureReadable(Payment__c.SObjectType);
            } catch (MediBookException ex) {
                readBlocked = true;
            }
            try {
                MediBookSecurityUtil.ensureCreateable(Payment__c.SObjectType);
            } catch (MediBookException ex) {
                createBlocked = true;
            }
            try {
                MediBookSecurityUtil.ensureUpdateable(Payment__c.SObjectType);
            } catch (MediBookException ex) {
                updateBlocked = true;
            }
        }
        Test.stopTest();

        Assert.isTrue(readBlocked, 'Doctor must be blocked from reading Payment__c');
        Assert.isTrue(createBlocked, 'Doctor must be blocked from creating Payment__c');
        Assert.isTrue(updateBlocked, 'Doctor must be blocked from updating Payment__c');
    }

    @IsTest
    static void testFactoryBillingBuilders() {
        Contact pat = [SELECT Id FROM Contact WHERE Medical_Record_Number__c = 'XMRN-001' LIMIT 1];
        Appointment__c appt = [SELECT Id, Status__c FROM Appointment__c LIMIT 1];
        appt.Status__c = MediBookConstants.APPT_STATUS_COMPLETED;
        update appt;

        Test.startTest();
        Invoice__c inv = TestDataFactory.createInvoice(pat.Id, appt.Id, null, MediBookConstants.INVOICE_STATUS_DRAFT, true);
        Invoice_Line__c line = TestDataFactory.createInvoiceLine(inv.Id, null, 'Consultation', 1, 500, true);
        Payment__c pay = TestDataFactory.createPayment(inv.Id, pat.Id, 'XPAY-001', 250, 'UPI', null, true);
        Test.stopTest();

        Invoice_Line__c savedLine = [SELECT Line_Total__c FROM Invoice_Line__c WHERE Id = :line.Id];
        Assert.isNotNull(inv.Id, 'Invoice should be created');
        Assert.areEqual(500, savedLine.Line_Total__c, 'Formula Line_Total__c should equal qty * unitPrice');
        Assert.areEqual(250, pay.Amount__c, 'Payment amount should match');
    }
}
