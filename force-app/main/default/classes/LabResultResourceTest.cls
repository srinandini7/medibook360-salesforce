@IsTest
private class LabResultResourceTest {
    @TestSetup
    static void setupData() {
        Hospital__c h = TestDataFactory.createHospital('RHOSP-01', 'REST Test Hospital', true);
        Department__c d = TestDataFactory.createDepartment(h.Id, 'RDEPT-01', 'REST Dept', true);
        Doctor__c doc = TestDataFactory.createDoctor(d.Id, 'RMED-001', 'Dr. REST One', true);
        Contact pat = TestDataFactory.createPatient('RMRN-001', 'RestPatient', '9444444444', Date.newInstance(1993, 6, 15), true);
        Datetime s = Datetime.newInstance(Date.today().addDays(1), Time.newInstance(10, 0, 0, 0));
        Appointment__c appt = TestDataFactory.createAppointment(pat.Id, doc.Id, s, s.addMinutes(30), MediBookConstants.APPT_TYPE_NEW, MediBookConstants.APPT_STATUS_BOOKED, true);
        Lab_Test__c lt = TestDataFactory.createLabTest('RLAB-01', 'REST CBC', 450, true);

        insert new List<Lab_Order__c>{
            TestDataFactory.createLabOrder(appt.Id, lt.Id, 'LOR-1001', MediBookConstants.LAB_ORDER_ORDERED, false),
            TestDataFactory.createLabOrder(appt.Id, lt.Id, 'LOR-1002', MediBookConstants.LAB_ORDER_SAMPLE_COLLECTED, false),
            TestDataFactory.createLabOrder(appt.Id, lt.Id, 'LOR-CANCELLED', MediBookConstants.LAB_ORDER_CANCELLED, false),
            TestDataFactory.createLabOrder(appt.Id, lt.Id, 'LOR-READY', MediBookConstants.LAB_ORDER_RESULT_READY, false)
        };
    }

    private static LabResultService.LabResultBatchResponse invokePost(String jsonBody) {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/lab-results/';
        req.httpMethod = 'POST';
        req.requestBody = (jsonBody == null) ? null : Blob.valueOf(jsonBody);
        RestContext.request = req;
        RestContext.response = new RestResponse();
        LabResultResource.ingestResults();
        return (LabResultService.LabResultBatchResponse) JSON.deserialize(
            RestContext.response.responseBody.toString(),
            LabResultService.LabResultBatchResponse.class
        );
    }

    @IsTest
    static void testSingleAndMultipleSuccess200() {
        String payload = '['
            + '{"externalLabReference":"LOR-1001","resultValue":"5.8","referenceRange":"4.0 - 6.0","resultTime":"2026-12-29T10:30:00Z"},'
            + '{"externalLabReference":"LOR-1002","resultValue":"Normal","referenceRange":"Normal","resultTime":"2026-12-29T10:45:00Z"}'
            + ']';

        Test.startTest();
        LabResultService.LabResultBatchResponse body = invokePost(payload);
        Test.stopTest();

        Assert.areEqual(200, RestContext.response.statusCode, 'All-success batch must return HTTP 200');
        Assert.areEqual(2, body.succeeded, 'Both records should succeed');
        Assert.areEqual(0, body.failed, 'Zero records should fail');

        Lab_Order__c lo1 = [SELECT Status__c, Result_Value__c, Reference_Range__c, Result_Received_At__c FROM Lab_Order__c WHERE External_Lab_Reference__c = 'LOR-1001'];
        Assert.areEqual(MediBookConstants.LAB_ORDER_RESULT_READY, lo1.Status__c, 'Status must update to Result Ready');
        Assert.areEqual('5.8', lo1.Result_Value__c, 'Result value should match');
        Assert.areEqual('4.0 - 6.0', lo1.Reference_Range__c, 'Reference range should match');
        Assert.isNotNull(lo1.Result_Received_At__c, 'Result timestamp should be populated');
    }

    @IsTest
    static void testPartialSuccessMissingCancelledAndDuplicate207() {
        String payload = '['
            + '{"externalLabReference":"LOR-1001","resultValue":"6.1","referenceRange":"4.0 - 6.0","resultTime":"2026-12-29T11:00:00Z"},'
            + '{"externalLabReference":"LOR-MISSING","resultValue":"1.0","referenceRange":"0.5 - 2.0","resultTime":"2026-12-29T11:00:00Z"},'
            + '{"externalLabReference":"LOR-CANCELLED","resultValue":"9.0","referenceRange":"4.0 - 6.0","resultTime":"2026-12-29T11:00:00Z"},'
            + '{"externalLabReference":"LOR-1002","resultValue":"A","referenceRange":"A","resultTime":"2026-12-29T11:00:00Z"},'
            + '{"externalLabReference":"LOR-1002","resultValue":"B","referenceRange":"B","resultTime":"2026-12-29T11:00:00Z"}'
            + ']';

        Test.startTest();
        LabResultService.LabResultBatchResponse body = invokePost(payload);
        Test.stopTest();

        Assert.areEqual(207, RestContext.response.statusCode, 'Partial failure batch must return HTTP 207');
        Assert.areEqual(5, body.total, 'All 5 submitted entries must be represented');
        Assert.areEqual(1, body.succeeded, 'Only LOR-1001 should succeed');
        Assert.areEqual(4, body.failed, 'Missing, Cancelled, and both duplicate LOR-1002 rows should fail');

        Lab_Order__c cancelled = [SELECT Status__c FROM Lab_Order__c WHERE External_Lab_Reference__c = 'LOR-CANCELLED'];
        Assert.areEqual(MediBookConstants.LAB_ORDER_CANCELLED, cancelled.Status__c, 'Cancelled order must not be overwritten');
    }

    @IsTest
    static void testExistingResultReadyRepeatUpdate() {
        String payload = '[{"externalLabReference":"LOR-READY","resultValue":"Amended 5.2","referenceRange":"4.0 - 6.0","resultTime":"2026-12-29T12:00:00Z"}]';

        Test.startTest();
        LabResultService.LabResultBatchResponse body = invokePost(payload);
        Test.stopTest();

        Assert.areEqual(200, RestContext.response.statusCode, 'Repeat delivery on Result Ready order should succeed with HTTP 200');
        Assert.areEqual(1, body.succeeded, 'One order updated');
        Lab_Order__c lo = [SELECT Result_Value__c, Status__c FROM Lab_Order__c WHERE External_Lab_Reference__c = 'LOR-READY'];
        Assert.areEqual('Amended 5.2', lo.Result_Value__c, 'Amended result value should be saved');
    }

    @IsTest
    static void testMalformedEmptyAndOversizedRequests400() {
        Test.startTest();
        invokePost(null);
        Assert.areEqual(400, RestContext.response.statusCode, 'Null body must return 400');
        invokePost('{not json');
        Assert.areEqual(400, RestContext.response.statusCode, 'Invalid JSON must return 400');
        invokePost('{"externalLabReference":"LOR-1001"}');
        Assert.areEqual(400, RestContext.response.statusCode, 'Non-array object must return 400');
        invokePost('[]');
        Assert.areEqual(400, RestContext.response.statusCode, 'Empty array must return 400');
        invokePost('["not-an-object"]');
        Assert.areEqual(400, RestContext.response.statusCode, 'Non-object array element must return 400');

        List<String> tooMany = new List<String>();
        for (Integer i = 0; i < 201; i++) {
            tooMany.add('{"externalLabReference":"X-' + i + '","resultValue":"1","referenceRange":"1","resultTime":"2026-12-29T10:00:00Z"}');
        }
        invokePost('[' + String.join(tooMany, ',') + ']');
        Assert.areEqual(400, RestContext.response.statusCode, '201 entries must return HTTP 400');
        Test.stopTest();
    }

    @IsTest
    static void testItemValidationErrorsReturn207() {
        String payload = '['
            + '{"externalLabReference":"","resultValue":"1","referenceRange":"1","resultTime":"2026-12-29T10:00:00Z"},'
            + '{"externalLabReference":"LOR-1001","resultValue":"","referenceRange":"1","resultTime":"2026-12-29T10:00:00Z"},'
            + '{"externalLabReference":"LOR-1001","resultValue":"1","referenceRange":"","resultTime":"2026-12-29T10:00:00Z"},'
            + '{"externalLabReference":"LOR-1001","resultValue":"1","referenceRange":"1","resultTime":"not-a-date"}'
            + ']';

        Test.startTest();
        LabResultService.LabResultBatchResponse body = invokePost(payload);
        Test.stopTest();

        Assert.areEqual(207, RestContext.response.statusCode, 'Item-level validation errors return 207');
        Assert.areEqual(4, body.failed, 'All 4 invalid entries must report item errors');
    }

    @IsTest
    static void testBulk200ResultsUsesOneQueryAndOneDml() {
        Appointment__c appt = [SELECT Id FROM Appointment__c LIMIT 1];
        Lab_Test__c lt = [SELECT Id FROM Lab_Test__c WHERE Test_Code__c = 'RLAB-01' LIMIT 1];

        List<Lab_Order__c> orders = new List<Lab_Order__c>();
        List<String> jsonItems = new List<String>();
        for (Integer i = 0; i < 200; i++) {
            String ref = 'LBULK-' + i;
            orders.add(TestDataFactory.createLabOrder(appt.Id, lt.Id, ref, MediBookConstants.LAB_ORDER_ORDERED, false));
            jsonItems.add('{"externalLabReference":"' + ref + '","resultValue":"' + i + '","referenceRange":"0-200","resultTime":"2026-12-29T10:00:00Z"}');
        }
        insert orders;

        String payload = '[' + String.join(jsonItems, ',') + ']';
        Test.startTest();
        Integer queriesBefore = Limits.getQueries();
        Integer dmlBefore = Limits.getDmlStatements();
        LabResultService.LabResultBatchResponse body = invokePost(payload);
        Integer queriesUsed = Limits.getQueries() - queriesBefore;
        Integer dmlUsed = Limits.getDmlStatements() - dmlBefore;
        Test.stopTest();

        Assert.areEqual(200, RestContext.response.statusCode, 'All 200 bulk records must return HTTP 200');
        Assert.areEqual(200, body.succeeded, 'All 200 bulk records must succeed');
        Assert.areEqual(1, queriesUsed, 'Bulk processing must use exactly 1 SOQL query');
        Assert.areEqual(1, dmlUsed, 'Bulk processing must use exactly 1 DML statement');
    }

    @IsTest
    static void testMissingPermissionReturns403() {
        String payload = '[{"externalLabReference":"LOR-1001","resultValue":"5.0","referenceRange":"4.0 - 6.0","resultTime":"2026-12-29T10:00:00Z"}]';
        LabResultService.simulateMissingPermission = true;

        Test.startTest();
        invokePost(payload);
        Test.stopTest();

        LabResultService.simulateMissingPermission = false;
        Assert.areEqual(403, RestContext.response.statusCode, 'Missing CRUD/FLS permission must return HTTP 403');
    }

    @IsTest
    static void testUnexpectedError500AndNullResponse() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/lab-results/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('[]');
        RestContext.request = req;
        RestContext.response = null;
        LabResultResource.simulateUnexpectedError = true;

        Test.startTest();
        LabResultResource.ingestResults();
        Test.stopTest();

        LabResultResource.simulateUnexpectedError = false;
        Assert.areEqual(500, RestContext.response.statusCode, 'Unexpected exception must return HTTP 500');
    }
}
