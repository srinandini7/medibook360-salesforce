/**
 * Apex REST endpoint for inbound laboratory results (US-01).
 * Endpoint: POST /services/apexrest/lab-results/
 */
@RestResource(urlMapping='/lab-results/*')
global with sharing class LabResultResource {
    @TestVisible
    private static Boolean simulateUnexpectedError = false;

    @HttpPost
    global static void ingestResults() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        if (res == null) {
            res = new RestResponse();
            RestContext.response = res;
        }
        res.addHeader('Content-Type', 'application/json');

        try {
            if (Test.isRunningTest() && simulateUnexpectedError) {
                throw new MediBookException('Simulated unexpected failure');
            }
            String rawBody = (req != null && req.requestBody != null) ? req.requestBody.toString() : null;
            LabResultService.ProcessingResult outcome = LabResultService.processJsonBody(rawBody);
            res.statusCode = outcome.httpStatus;
            res.responseBody = Blob.valueOf(JSON.serialize(outcome.body));
        } catch (Exception ex) {
            res.statusCode = 500;
            LabResultService.LabResultBatchResponse err = new LabResultService.LabResultBatchResponse();
            err.failed = 1;
            err.results.add(new LabResultService.LabResultItemResponse(null, 'error', 'Internal server error processing lab results.'));
            res.responseBody = Blob.valueOf(JSON.serialize(err));
        }
    }
}
