/**
 * Centralized constants aligned with live MediBook360Org picklist values.
 */
public with sharing class MediBookConstants {
    // Appointment__c.Status__c
    public static final String APPT_STATUS_BOOKED = 'Booked';
    public static final String APPT_STATUS_CHECKED_IN = 'Checked-in';
    public static final String APPT_STATUS_COMPLETED = 'Completed';
    public static final String APPT_STATUS_CANCELLED = 'Cancelled';
    public static final String APPT_STATUS_NO_SHOW = 'No-show';

    // Appointment__c.Type__c
    public static final String APPT_TYPE_NEW = 'New';
    public static final String APPT_TYPE_FOLLOW_UP = 'Follow-up';
    public static final String APPT_TYPE_TELECONSULTATION = 'Teleconsultation';

    // Lab_Order__c.Status__c
    public static final String LAB_ORDER_ORDERED = 'Ordered';
    public static final String LAB_ORDER_SAMPLE_COLLECTED = 'Sample Collected';
    public static final String LAB_ORDER_RESULT_READY = 'Result Ready';
    public static final String LAB_ORDER_CANCELLED = 'Cancelled';

    // Contact.PIN_Lookup_Status__c
    public static final String PIN_STATUS_SUCCESS = 'Success';
    public static final String PIN_STATUS_NOT_FOUND = 'Not Found';
    public static final String PIN_STATUS_FAILED = 'Failed';

    // Invoice__c.Status__c
    public static final String INVOICE_STATUS_DRAFT = 'Draft';
    public static final String INVOICE_STATUS_ISSUED = 'Issued';
    public static final String INVOICE_STATUS_PAID = 'Paid';
    public static final String INVOICE_STATUS_CANCELLED = 'Cancelled';

    // Payment__c.Status__c
    public static final String PAYMENT_STATUS_PENDING = 'Pending';
    public static final String PAYMENT_STATUS_COMPLETED = 'Completed';
    public static final String PAYMENT_STATUS_FAILED = 'Failed';
    public static final String PAYMENT_STATUS_REFUNDED = 'Refunded';

    // Slot engine defaults
    public static final Integer DEFAULT_SLOT_MINUTES = 30;
    public static final Integer MAX_BOOKING_DAYS_AHEAD = 30;
    public static final String EMPTY_SLOTS_MESSAGE = 'No slots — the doctor is not available on this day';
}
