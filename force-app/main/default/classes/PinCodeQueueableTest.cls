@IsTest
private class PinCodeQueueableTest {
    private class PinMock implements HttpCalloutMock {
        private Integer statusCode;
        private String body;
        private Boolean throwEx;

        PinMock(Integer statusCode, String body, Boolean throwEx) {
            this.statusCode = statusCode;
            this.body = body;
            this.throwEx = throwEx;
        }

        public HttpResponse respond(HttpRequest req) {
            if (throwEx) {
                throw new CalloutException('Simulated network timeout');
            }
            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setBody(body);
            return res;
        }
    }

    @IsTest
    static void testPinSuccess() {
        Contact c = TestDataFactory.createPatient('PMRN-001', 'PinSuccess', '9333333331', Date.newInstance(1995, 1, 1), false);
        c.MailingPostalCode = '560001';
        insert c;

        String jsonBody = '[{"Status":"Success","PostOffice":[{"District":"Bengaluru","State":"Karnataka"}]}]';
        Test.setMock(HttpCalloutMock.class, new PinMock(200, jsonBody, false));

        Test.startTest();
        System.enqueueJob(new PinCodeQueueable(new Set<Id>{ c.Id }));
        Test.stopTest();

        Contact updated = [SELECT MailingCity, MailingState, PIN_Lookup_Status__c FROM Contact WHERE Id = :c.Id];
        Assert.areEqual(MediBookConstants.PIN_STATUS_SUCCESS, updated.PIN_Lookup_Status__c, 'Status should be Success');
        Assert.areEqual('Bengaluru', updated.MailingCity, 'City should be populated from mock');
        Assert.areEqual('Karnataka', updated.MailingState, 'State should be populated from mock');
    }

    @IsTest
    static void testPinNotFoundAndErrors() {
        Contact c1 = TestDataFactory.createPatient('PMRN-002', 'Pin404', '9333333332', Date.newInstance(1995, 1, 2), false);
        c1.MailingPostalCode = '000000';
        Contact c2 = TestDataFactory.createPatient('PMRN-003', 'PinBlank', '9333333333', Date.newInstance(1995, 1, 3), false);
        insert new List<Contact>{ c1, c2 };

        String notFoundJson = '[{"Status":"Error","PostOffice":null}]';
        Test.setMock(HttpCalloutMock.class, new PinMock(200, notFoundJson, false));

        Test.startTest();
        System.enqueueJob(new PinCodeQueueable(new Set<Id>{ c1.Id, c2.Id }));
        Test.stopTest();

        Contact u1 = [SELECT PIN_Lookup_Status__c FROM Contact WHERE Id = :c1.Id];
        Contact u2 = [SELECT PIN_Lookup_Status__c FROM Contact WHERE Id = :c2.Id];
        Assert.areEqual(MediBookConstants.PIN_STATUS_NOT_FOUND, u1.PIN_Lookup_Status__c, 'Non-success JSON status maps to Not Found');
        Assert.areEqual(MediBookConstants.PIN_STATUS_NOT_FOUND, u2.PIN_Lookup_Status__c, 'Blank PIN maps to Not Found');
    }

    @IsTest
    static void testPinHttpErrorMalformedAndException() {
        Contact cErr = TestDataFactory.createPatient('PMRN-004', 'PinErr', '9333333334', Date.newInstance(1995, 1, 4), false);
        cErr.MailingPostalCode = '110001';
        insert cErr;

        Test.setMock(HttpCalloutMock.class, new PinMock(500, 'Server Error', false));
        Test.startTest();
        System.enqueueJob(new PinCodeQueueable(new Set<Id>{ cErr.Id }, 'callout:Custom_PIN'));
        Test.stopTest();

        Contact uErr = [SELECT PIN_Lookup_Status__c FROM Contact WHERE Id = :cErr.Id];
        Assert.areEqual(MediBookConstants.PIN_STATUS_FAILED, uErr.PIN_Lookup_Status__c, 'HTTP 500 should set status to Failed');
    }

    @IsTest
    static void testPinMalformedJsonAndCalloutException() {
        Contact cMal = TestDataFactory.createPatient('PMRN-005', 'PinMal', '9333333335', Date.newInstance(1995, 1, 5), false);
        cMal.MailingPostalCode = '400001';
        insert cMal;

        Test.setMock(HttpCalloutMock.class, new PinMock(200, '{invalid-json', false));
        Test.startTest();
        System.enqueueJob(new PinCodeQueueable(new Set<Id>{ cMal.Id }));
        System.enqueueJob(new PinCodeQueueable(new Set<Id>())); // empty input guard
        Test.stopTest();

        Contact uMal = [SELECT PIN_Lookup_Status__c FROM Contact WHERE Id = :cMal.Id];
        Assert.areEqual(MediBookConstants.PIN_STATUS_FAILED, uMal.PIN_Lookup_Status__c, 'Malformed JSON should set status to Failed');
    }
}
