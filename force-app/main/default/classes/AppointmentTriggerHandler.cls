/**
 * Trigger handler for Appointment__c:
 * - beforeInsert/beforeUpdate: delegates conflict validation to AppointmentBookingService (untouched).
 * - beforeDelete/after*: delegates Assigned_Doctor__c managed sharing to MediBookSharingService (Wave 4B).
 */
public with sharing class AppointmentTriggerHandler {
    public static void beforeInsert(List<Appointment__c> newList) {
        AppointmentBookingService.validateAndPreventConflicts(newList, null);
    }

    public static void beforeUpdate(List<Appointment__c> newList, Map<Id, Appointment__c> oldMap) {
        AppointmentBookingService.validateAndPreventConflicts(newList, oldMap);
    }

    public static void beforeDelete(Map<Id, Appointment__c> oldMap) {
        if (oldMap != null && !oldMap.isEmpty()) {
            MediBookSharingService.captureChildNotesBeforeAppointmentDelete(oldMap.keySet());
        }
    }

    public static void afterInsert(List<Appointment__c> newList) {
        MediBookSharingService.syncAppointmentShares(newList, false);
    }

    public static void afterUpdate(List<Appointment__c> newList, Map<Id, Appointment__c> oldMap) {
        List<Appointment__c> shareChanged = new List<Appointment__c>();
        Boolean doctorReassigned = false;
        for (Appointment__c appt : newList) {
            Appointment__c prev = (oldMap != null) ? oldMap.get(appt.Id) : null;
            if (prev == null) {
                continue;
            }
            if (prev.Doctor__c != appt.Doctor__c) {
                shareChanged.add(appt);
                doctorReassigned = true;
            } else if (prev.OwnerId != appt.OwnerId) {
                shareChanged.add(appt);
            }
        }
        if (!shareChanged.isEmpty()) {
            MediBookSharingService.syncAppointmentShares(shareChanged, doctorReassigned);
        }
    }

    public static void afterDelete() {
        MediBookSharingService.cleanupOrphanedNoteSharesAfterAppointmentDelete();
    }

    public static void afterUndelete(List<Appointment__c> newList) {
        MediBookSharingService.syncAppointmentShares(newList, true);
    }
}
