@IsTest
private class DoctorIdentityGuardrailsTest {
    @TestSetup
    static void setupData() {
        Hospital__c h = TestDataFactory.createHospital('WHOSP-01', 'Guardrail Test Hospital', true);
        TestDataFactory.createDepartment(h.Id, 'WDEPT-01', 'Guardrail Dept', true);

        String suffix = String.valueOf(Crypto.getRandomInteger()).replace('-', '').left(6);
        TestDataFactory.createPlatformTestUser('a' + suffix, true);
        TestDataFactory.createPlatformTestUser('b' + suffix, true);
    }

    @IsTest
    static void testBlankAssignmentReassignmentAndClearing() {
        Department__c dept = [SELECT Id FROM Department__c WHERE Department_Code__c = 'WDEPT-01' LIMIT 1];
        List<User> users = [SELECT Id FROM User WHERE Email LIKE 'mbdoc.%@medibook360.test.invalid' ORDER BY Username ASC LIMIT 2];
        User u1 = users[0];
        User u2 = users[1];

        Test.startTest();
        // Multiple blank User__c records must succeed (proves blank key = NULL, not colliding empty strings)
        Doctor__c doc1 = TestDataFactory.createDoctor(dept.Id, 'WMED-001', 'Dr. Lifecycle 1', true);
        Doctor__c doc2 = TestDataFactory.createDoctor(dept.Id, 'WMED-002', 'Dr. Lifecycle 2', true);

        // Assign u1 to doc1
        doc1.User__c = u1.Id;
        update doc1;

        // Reassign doc1 from u1 -> u2; u1 must now be released and u2 must now be locked
        doc1.User__c = u2.Id;
        update doc1;

        doc2.User__c = u1.Id;
        update doc2; // Proves u1's key was updated away from doc1

        Doctor__c doc3 = TestDataFactory.createDoctor(dept.Id, 'WMED-003', 'Dr. Lifecycle 3', true);
        Boolean u2BlockedWhileHeld = false;
        try {
            doc3.User__c = u2.Id;
            update doc3;
        } catch (DmlException ex) {
            u2BlockedWhileHeld = ex.getDmlType(0) == StatusCode.DUPLICATE_VALUE
                || ex.getMessage().contains('DUPLICATE_VALUE');
        }

        // Clear doc1.User__c -> u2 must now be released and assignable to doc3
        doc1.User__c = null;
        update doc1;

        doc3.User__c = u2.Id;
        update doc3;
        Test.stopTest();

        Assert.isTrue(u2BlockedWhileHeld, 'Reassigned User__c must hold unique key and block duplicate assignment');
        Assert.areEqual(u2.Id, [SELECT User__c FROM Doctor__c WHERE Id = :doc3.Id].User__c, 'Clearing User__c must release unique key for reuse');
    }

    @IsTest
    static void testDuplicateMappingRejectedAndMultipleBlanksAllowed() {
        Department__c dept = [SELECT Id FROM Department__c WHERE Department_Code__c = 'WDEPT-01' LIMIT 1];
        User u1 = [SELECT Id FROM User WHERE Email LIKE 'mbdoc.%@medibook360.test.invalid' ORDER BY Username ASC LIMIT 1];

        Doctor__c doc1 = TestDataFactory.createDoctor(dept.Id, 'WMED-010', 'Dr. Unmapped 1', true);
        Doctor__c doc2 = TestDataFactory.createDoctor(dept.Id, 'WMED-011', 'Dr. Unmapped 2', true);

        doc1.User__c = u1.Id;
        update doc1;

        Boolean dupRejected = false;
        Test.startTest();
        try {
            doc2.User__c = u1.Id;
            update doc2;
        } catch (DmlException ex) {
            dupRejected = ex.getDmlType(0) == StatusCode.DUPLICATE_VALUE
                || ex.getMessage().contains('DUPLICATE_VALUE');
        }
        Test.stopTest();

        Assert.isTrue(dupRejected, 'Duplicate User__c mapping must be rejected by unique User_Id_Key__c');
    }

    @IsTest
    static void testInactiveUserBlockedAndAdminEditAllowed() {
        Department__c dept = [SELECT Id FROM Department__c WHERE Department_Code__c = 'WDEPT-01' LIMIT 1];
        User u1 = [SELECT Id, IsActive FROM User WHERE Email LIKE 'mbdoc.%@medibook360.test.invalid' ORDER BY Username ASC LIMIT 1];
        User u2 = [SELECT Id, IsActive FROM User WHERE Email LIKE 'mbdoc.%@medibook360.test.invalid' ORDER BY Username ASC LIMIT 1 OFFSET 1];

        Doctor__c existingDoc = TestDataFactory.createDoctor(dept.Id, 'WMED-020', 'Dr. Existing Active', false);
        existingDoc.User__c = u1.Id;
        insert existingDoc;

        User adminUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
        System.runAs(adminUser) {
            u1.IsActive = false;
            update u1;
        }

        Boolean newInactiveBlocked = false;
        Boolean reassignInactiveBlocked = false;
        Test.startTest();
        try {
            Doctor__c badNew = TestDataFactory.createDoctor(dept.Id, 'WMED-021', 'Dr. Bad New', false);
            badNew.User__c = u1.Id;
            insert badNew;
        } catch (DmlException ex) {
            newInactiveBlocked = ex.getMessage().contains('active Salesforce User');
        }

        Doctor__c targetDoc = TestDataFactory.createDoctor(dept.Id, 'WMED-022', 'Dr. Reassign Target', false);
        targetDoc.User__c = u2.Id;
        insert targetDoc;

        try {
            targetDoc.User__c = u1.Id;
            update targetDoc;
        } catch (DmlException ex) {
            reassignInactiveBlocked = ex.getMessage().contains('active Salesforce User');
        }

        // Unrelated admin edit on existingDoc while User__c stays unchanged must succeed
        existingDoc.Active__c = false;
        update existingDoc;

        // Legitimate unmapping of inactive user must succeed
        existingDoc.User__c = null;
        update existingDoc;
        Test.stopTest();

        Doctor__c reloaded = [SELECT Active__c, User__c FROM Doctor__c WHERE Id = :existingDoc.Id];
        Assert.isTrue(newInactiveBlocked, 'New Doctor mapped to inactive User must be rejected');
        Assert.isTrue(reassignInactiveBlocked, 'Reassigning Doctor to inactive User must be rejected');
        Assert.isFalse(reloaded.Active__c, 'Admin edit without changing User__c must succeed');
        Assert.isNull(reloaded.User__c, 'Unmapping inactive user must succeed');
    }

    @IsTest
    static void testBulkDoctorsBlankAndMapped() {
        Department__c dept = [SELECT Id FROM Department__c WHERE Department_Code__c = 'WDEPT-01' LIMIT 1];
        User u1 = [SELECT Id FROM User WHERE Email LIKE 'mbdoc.%@medibook360.test.invalid' ORDER BY Username ASC LIMIT 1];

        List<Doctor__c> docs = new List<Doctor__c>();
        for (Integer i = 0; i < 20; i++) {
            Doctor__c d = TestDataFactory.createDoctor(dept.Id, 'WMED-B' + String.valueOf(i).leftPad(3, '0'), 'Dr. Bulk ' + i, false);
            if (i == 0) {
                d.User__c = u1.Id;
            }
            docs.add(d);
        }

        Test.startTest();
        insert docs;

        // Confirm duplicate in bulk update fails cleanly
        Boolean bulkDupRejected = false;
        try {
            docs[1].User__c = u1.Id;
            update docs[1];
        } catch (DmlException ex) {
            bulkDupRejected = ex.getDmlType(0) == StatusCode.DUPLICATE_VALUE
                || ex.getMessage().contains('DUPLICATE_VALUE');
        }
        Test.stopTest();

        Integer mapped = [SELECT COUNT() FROM Doctor__c WHERE Department__c = :dept.Id AND User__c != NULL];
        Integer blank = [SELECT COUNT() FROM Doctor__c WHERE Department__c = :dept.Id AND User__c = NULL];
        Assert.areEqual(1, mapped, 'Exactly 1 bulk doctor should have User__c populated');
        Assert.areEqual(19, blank, 'Remaining 19 bulk doctors should have blank User__c');
        Assert.isTrue(bulkDupRejected, 'Duplicate mapping against bulk-inserted doctor must be rejected');
    }
}
