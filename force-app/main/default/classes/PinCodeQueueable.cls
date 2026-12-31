/**
 * Queueable Apex job for PIN-code lookup using a configurable Named Credential endpoint.
 * Note: No production endpoint or Named Credential is currently configured in MediBook360Org.
 * Do NOT enqueue against live production until an approved Named Credential is provisioned.
 */
public with sharing class PinCodeQueueable implements Queueable, Database.AllowsCallouts {
    private static final String DEFAULT_NAMED_CREDENTIAL = 'callout:Postal_PIN_API';
    private static final Integer MAX_CALLOUTS = 100;

    private final Set<Id> contactIds;
    private final String endpointBase;

    public PinCodeQueueable(Set<Id> contactIds) {
        this(contactIds, DEFAULT_NAMED_CREDENTIAL);
    }

    public PinCodeQueueable(Set<Id> contactIds, String endpointBase) {
        this.contactIds = (contactIds == null) ? new Set<Id>() : new Set<Id>(contactIds);
        this.endpointBase = String.isBlank(endpointBase) ? DEFAULT_NAMED_CREDENTIAL : endpointBase;
    }

    public void execute(QueueableContext context) {
        if (contactIds.isEmpty()) {
            return;
        }

        List<Contact> contacts = [
            SELECT Id, MailingPostalCode, MailingCity, MailingState, PIN_Lookup_Status__c
            FROM Contact
            WHERE Id IN :contactIds
            WITH USER_MODE
            LIMIT :MAX_CALLOUTS
        ];

        List<Contact> updates = new List<Contact>();
        Http http = new Http();

        for (Contact c : contacts) {
            Contact upd = new Contact(Id = c.Id);
            if (String.isBlank(c.MailingPostalCode)) {
                upd.PIN_Lookup_Status__c = MediBookConstants.PIN_STATUS_NOT_FOUND;
                updates.add(upd);
                continue;
            }

            try {
                HttpRequest req = new HttpRequest();
                req.setEndpoint(endpointBase + '/pincode/' + EncodingUtil.urlEncode(c.MailingPostalCode.trim(), 'UTF-8'));
                req.setMethod('GET');
                req.setTimeout(10000);

                HttpResponse res = http.send(req);
                if (res.getStatusCode() != 200 || String.isBlank(res.getBody())) {
                    upd.PIN_Lookup_Status__c = (res.getStatusCode() == 404)
                        ? MediBookConstants.PIN_STATUS_NOT_FOUND
                        : MediBookConstants.PIN_STATUS_FAILED;
                } else {
                    parseResponse(res.getBody(), upd);
                }
            } catch (Exception ex) {
                upd.PIN_Lookup_Status__c = MediBookConstants.PIN_STATUS_FAILED;
            }
            updates.add(upd);
        }

        if (!updates.isEmpty()) {
            Database.update(updates, false, AccessLevel.USER_MODE);
        }
    }

    private static void parseResponse(String body, Contact upd) {
        try {
            Object parsed = JSON.deserializeUntyped(body);
            if (!(parsed instanceof List<Object>)) {
                upd.PIN_Lookup_Status__c = MediBookConstants.PIN_STATUS_FAILED;
                return;
            }
            List<Object> items = (List<Object>) parsed;
            if (items.isEmpty() || !(items[0] instanceof Map<String, Object>)) {
                upd.PIN_Lookup_Status__c = MediBookConstants.PIN_STATUS_NOT_FOUND;
                return;
            }
            Map<String, Object> root = (Map<String, Object>) items[0];
            String status = (String) root.get('Status');
            if ('Success'.equalsIgnoreCase(status) && root.get('PostOffice') instanceof List<Object>) {
                List<Object> offices = (List<Object>) root.get('PostOffice');
                if (!offices.isEmpty() && offices[0] instanceof Map<String, Object>) {
                    Map<String, Object> firstOffice = (Map<String, Object>) offices[0];
                    upd.MailingCity = (String) firstOffice.get('District');
                    upd.MailingState = (String) firstOffice.get('State');
                    if (String.isNotBlank(upd.MailingState)) {
                        upd.MailingCountry = 'India';
                    }
                    upd.PIN_Lookup_Status__c = MediBookConstants.PIN_STATUS_SUCCESS;
                    return;
                }
            }
            upd.PIN_Lookup_Status__c = MediBookConstants.PIN_STATUS_NOT_FOUND;
        } catch (JSONException je) {
            upd.PIN_Lookup_Status__c = MediBookConstants.PIN_STATUS_FAILED;
        }
    }
}
