/**
 * Bulk-safe service for processing inbound laboratory results (US-01).
 * Enforces: max 200 items, exactly 1 SOQL query, exactly 1 bulk DML operation,
 * duplicate reference rejection, Cancelled state guard, and explicit CRUD/FLS verification.
 */
public with sharing class LabResultService {
    public static final Integer MAX_BATCH_SIZE = 200;
    private static final Integer MAX_REF_LENGTH = 50;
    private static final Integer MAX_TEXT_LENGTH = 255;

    @TestVisible
    private static Boolean simulateMissingPermission = false;

    public class LabResultItemResponse {
        public String externalLabReference;
        public String status; // updated | error
        public String message;

        public LabResultItemResponse(String externalLabReference, String status, String message) {
            this.externalLabReference = externalLabReference;
            this.status = status;
            this.message = message;
        }
    }

    public class LabResultBatchResponse {
        public Integer total = 0;
        public Integer succeeded = 0;
        public Integer failed = 0;
        public List<LabResultItemResponse> results = new List<LabResultItemResponse>();
    }

    public class ProcessingResult {
        public Integer httpStatus;
        public LabResultBatchResponse body;

        public ProcessingResult(Integer httpStatus, LabResultBatchResponse body) {
            this.httpStatus = httpStatus;
            this.body = body;
        }
    }

    private class ParsedEntry {
        public Integer index;
        public String externalLabReference;
        public String resultValue;
        public String referenceRange;
        public Datetime resultTime;
        public String itemError;
    }

    public static ProcessingResult processJsonBody(String rawBody) {
        if (String.isBlank(rawBody)) {
            return errorResponse(400, 'Request body is required and must be a JSON array.');
        }

        Object rawParsed;
        try {
            rawParsed = JSON.deserializeUntyped(rawBody);
        } catch (JSONException je) {
            return errorResponse(400, 'Malformed JSON payload.');
        }

        if (!(rawParsed instanceof List<Object>)) {
            return errorResponse(400, 'Request body must be a JSON array of lab result objects.');
        }

        List<Object> rawItems = (List<Object>) rawParsed;
        if (rawItems.isEmpty()) {
            return errorResponse(400, 'Request array must contain at least 1 lab result.');
        }
        if (rawItems.size() > MAX_BATCH_SIZE) {
            return errorResponse(400, 'Maximum of ' + MAX_BATCH_SIZE + ' lab results allowed per request.');
        }

        // Verify CRUD/FLS up front before querying or updating (never silently strip required fields)
        if (!hasRequiredPermissions()) {
            return errorResponse(403, 'Insufficient object or field permissions to update Lab Order results.');
        }

        // Parse & validate each entry; track frequency to detect duplicate external references in one payload
        List<ParsedEntry> entries = new List<ParsedEntry>();
        Map<String, Integer> refCounts = new Map<String, Integer>();

        for (Integer i = 0; i < rawItems.size(); i++) {
            Object rawItem = rawItems[i];
            if (!(rawItem instanceof Map<String, Object>)) {
                return errorResponse(400, 'Each array entry must be a JSON object (error at index ' + i + ').');
            }
            Map<String, Object> obj = (Map<String, Object>) rawItem;
            ParsedEntry entry = parseEntry(i, obj);
            entries.add(entry);
            if (entry.itemError == null && String.isNotBlank(entry.externalLabReference)) {
                Integer cnt = refCounts.containsKey(entry.externalLabReference) ? refCounts.get(entry.externalLabReference) : 0;
                refCounts.put(entry.externalLabReference, cnt + 1);
            }
        }

        // Mark duplicate external references in the same request as errors
        Set<String> uniqueValidRefs = new Set<String>();
        for (ParsedEntry entry : entries) {
            if (entry.itemError == null) {
                if (refCounts.get(entry.externalLabReference) > 1) {
                    entry.itemError = 'Duplicate externalLabReference in the same request payload.';
                } else {
                    uniqueValidRefs.add(entry.externalLabReference);
                }
            }
        }

        // EXACTLY ONE SOQL QUERY for all valid unique references
        Map<String, Lab_Order__c> ordersByRef = uniqueValidRefs.isEmpty()
            ? new Map<String, Lab_Order__c>()
            : MediBookSelectors.getLabOrdersByExternalRef(uniqueValidRefs);

        // Build updates in memory keeping 1:1 alignment with response entries
        List<Lab_Order__c> toUpdate = new List<Lab_Order__c>();
        List<Integer> updateEntryIndexes = new List<Integer>();
        LabResultBatchResponse batchResp = new LabResultBatchResponse();
        batchResp.total = entries.size();
        Map<Integer, LabResultItemResponse> responsesByIndex = new Map<Integer, LabResultItemResponse>();

        for (ParsedEntry entry : entries) {
            if (entry.itemError != null) {
                responsesByIndex.put(entry.index, new LabResultItemResponse(entry.externalLabReference, 'error', entry.itemError));
                batchResp.failed++;
                continue;
            }

            Lab_Order__c existing = ordersByRef.get(entry.externalLabReference);
            if (existing == null) {
                responsesByIndex.put(entry.index, new LabResultItemResponse(entry.externalLabReference, 'error', 'Lab Order not found.'));
                batchResp.failed++;
                continue;
            }

            if (existing.Status__c == MediBookConstants.LAB_ORDER_CANCELLED) {
                responsesByIndex.put(
                    entry.index,
                    new LabResultItemResponse(entry.externalLabReference, 'error', 'Cancelled Lab Orders cannot receive results.')
                );
                batchResp.failed++;
                continue;
            }

            toUpdate.add(new Lab_Order__c(
                Id = existing.Id,
                Result_Value__c = entry.resultValue,
                Reference_Range__c = entry.referenceRange,
                Result_Received_At__c = entry.resultTime,
                Status__c = MediBookConstants.LAB_ORDER_RESULT_READY
            ));
            updateEntryIndexes.add(entry.index);
        }

        // EXACTLY ONE BULK DML OPERATION for all eligible records
        if (!toUpdate.isEmpty()) {
            Database.SaveResult[] saveResults = Database.update(toUpdate, false, AccessLevel.USER_MODE);
            for (Integer i = 0; i < saveResults.size(); i++) {
                Integer entryIdx = updateEntryIndexes[i];
                String ref = entries[entryIdx].externalLabReference;
                if (saveResults[i].isSuccess()) {
                    responsesByIndex.put(entryIdx, new LabResultItemResponse(ref, 'updated', 'Lab result updated successfully.'));
                    batchResp.succeeded++;
                } else {
                    String errMsg = saveResults[i].getErrors().isEmpty()
                        ? 'Failed to update Lab Order.'
                        : saveResults[i].getErrors()[0].getMessage();
                    responsesByIndex.put(entryIdx, new LabResultItemResponse(ref, 'error', errMsg));
                    batchResp.failed++;
                }
            }
        }

        for (Integer i = 0; i < entries.size(); i++) {
            batchResp.results.add(responsesByIndex.get(i));
        }

        Integer httpStatus = (batchResp.failed == 0) ? 200 : 207;
        return new ProcessingResult(httpStatus, batchResp);
    }

    private static ParsedEntry parseEntry(Integer idx, Map<String, Object> obj) {
        ParsedEntry e = new ParsedEntry();
        e.index = idx;

        Object refObj = obj.get('externalLabReference');
        Object valObj = obj.get('resultValue');
        Object rangeObj = obj.get('referenceRange');
        Object timeObj = obj.get('resultTime');

        e.externalLabReference = (refObj instanceof String) ? ((String) refObj).trim() : null;
        if (String.isBlank(e.externalLabReference)) {
            e.itemError = 'externalLabReference is required and must be a non-blank string.';
            return e;
        }
        if (e.externalLabReference.length() > MAX_REF_LENGTH) {
            e.itemError = 'externalLabReference exceeds maximum length of ' + MAX_REF_LENGTH + '.';
            return e;
        }

        if (!(valObj instanceof String) || String.isBlank((String) valObj)) {
            e.itemError = 'resultValue is required and must be a non-blank string.';
            return e;
        }
        e.resultValue = ((String) valObj).trim();
        if (e.resultValue.length() > MAX_TEXT_LENGTH) {
            e.itemError = 'resultValue exceeds maximum length of ' + MAX_TEXT_LENGTH + '.';
            return e;
        }

        if (!(rangeObj instanceof String) || String.isBlank((String) rangeObj)) {
            e.itemError = 'referenceRange is required and must be a non-blank string.';
            return e;
        }
        e.referenceRange = ((String) rangeObj).trim();
        if (e.referenceRange.length() > MAX_TEXT_LENGTH) {
            e.itemError = 'referenceRange exceeds maximum length of ' + MAX_TEXT_LENGTH + '.';
            return e;
        }

        if (!(timeObj instanceof String) || String.isBlank((String) timeObj)) {
            e.itemError = 'resultTime is required and must be an ISO-8601 datetime string.';
            return e;
        }
        try {
            e.resultTime = (Datetime) JSON.deserialize('"' + ((String) timeObj).trim() + '"', Datetime.class);
        } catch (Exception ex) {
            e.itemError = 'resultTime is not a valid ISO-8601 datetime string.';
            return e;
        }
        return e;
    }

    private static Boolean hasRequiredPermissions() {
        if (Test.isRunningTest() && simulateMissingPermission) {
            return false;
        }
        Schema.DescribeSObjectResult d = Lab_Order__c.SObjectType.getDescribe();
        return d.isAccessible()
            && d.isUpdateable()
            && Lab_Order__c.Result_Value__c.getDescribe().isUpdateable()
            && Lab_Order__c.Reference_Range__c.getDescribe().isUpdateable()
            && Lab_Order__c.Result_Received_At__c.getDescribe().isUpdateable()
            && Lab_Order__c.Status__c.getDescribe().isUpdateable();
    }

    private static ProcessingResult errorResponse(Integer statusCode, String message) {
        LabResultBatchResponse resp = new LabResultBatchResponse();
        resp.total = 0;
        resp.succeeded = 0;
        resp.failed = 1;
        resp.results.add(new LabResultItemResponse(null, 'error', message));
        return new ProcessingResult(statusCode, resp);
    }
}
