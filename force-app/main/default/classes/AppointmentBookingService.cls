/**
 * Concurrency-safe appointment conflict validation using deterministic Doctor__c FOR UPDATE locking.
 * Overlap formula: ExistingStart < NewEnd AND ExistingEnd > NewStart.
 * Blocks active statuses (Booked, Checked-in, Completed). Allows Cancelled and No-show.
 */
public with sharing class AppointmentBookingService {
    @TestVisible
    private static Boolean simulateLockError = false;

    public static final String CONFLICT_ERROR =
        'This doctor already has an appointment during the selected time. Please choose another slot.';
    public static final String LOCK_ERROR =
        'Could not reserve the doctor schedule due to a concurrent booking. Please retry in a moment.';

    public static void validateAndPreventConflicts(List<Appointment__c> records, Map<Id, Appointment__c> oldMap) {
        if (records == null || records.isEmpty()) {
            return;
        }

        Set<String> blockingStatuses = SlotService.getBlockingStatuses();
        List<Appointment__c> candidates = new List<Appointment__c>();
        Set<Id> doctorIds = new Set<Id>();
        Set<Id> excludeIds = new Set<Id>();
        Datetime minStart;
        Datetime maxEnd;

        for (Appointment__c appt : records) {
            if (appt.Doctor__c == null || appt.Start__c == null || appt.End__c == null) {
                continue;
            }
            if (!blockingStatuses.contains(appt.Status__c)) {
                continue;
            }
            if (appt.End__c <= appt.Start__c) {
                continue; // Handled by Valid_Appointment_Times validation rule
            }
            if (oldMap != null && oldMap.containsKey(appt.Id)) {
                Appointment__c prev = oldMap.get(appt.Id);
                Boolean relevantChange =
                    prev.Doctor__c != appt.Doctor__c
                    || prev.Start__c != appt.Start__c
                    || prev.End__c != appt.End__c
                    || prev.Status__c != appt.Status__c;
                if (!relevantChange) {
                    continue;
                }
                excludeIds.add(appt.Id);
            }
            candidates.add(appt);
            doctorIds.add(appt.Doctor__c);
            minStart = (minStart == null || appt.Start__c < minStart) ? appt.Start__c : minStart;
            maxEnd = (maxEnd == null || appt.End__c > maxEnd) ? appt.End__c : maxEnd;
        }

        if (candidates.isEmpty()) {
            return;
        }

        // Acquire parent locks on Doctor__c (no ORDER BY — disallowed with FOR UPDATE)
        try {
            if (Test.isRunningTest() && simulateLockError) {
                throw new QueryException('UNABLE_TO_LOCK_ROW: simulated lock conflict');
            }
            List<Doctor__c> lockedDoctors = MediBookOccupancyHelper.lockDoctors(doctorIds);
            if (lockedDoctors.isEmpty()) {
                return;
            }
        } catch (QueryException qe) {
            for (Appointment__c appt : candidates) {
                appt.addError(LOCK_ERROR);
            }
            return;
        }

        // Fetch ONLY non-PII occupancy time windows via narrow without sharing helper
        // so conflict detection works across all record owners under Private Appointment__c OWD.
        Map<Id, List<MediBookOccupancyHelper.TimeWindow>> existingByDoctor =
            MediBookOccupancyHelper.getBlockingWindowsByDoctor(
                doctorIds, blockingStatuses, minStart, maxEnd, excludeIds
            );

        // Check both persisted records and earlier accepted records in the same bulk transaction
        Map<Id, List<Appointment__c>> acceptedByDoctor = new Map<Id, List<Appointment__c>>();
        for (Appointment__c appt : candidates) {
            Boolean hasConflict = false;
            if (existingByDoctor.containsKey(appt.Doctor__c)) {
                for (MediBookOccupancyHelper.TimeWindow existing : existingByDoctor.get(appt.Doctor__c)) {
                    if (existing.startDt < appt.End__c && existing.endDt > appt.Start__c) {
                        hasConflict = true;
                        break;
                    }
                }
            }
            if (!hasConflict && acceptedByDoctor.containsKey(appt.Doctor__c)) {
                for (Appointment__c accepted : acceptedByDoctor.get(appt.Doctor__c)) {
                    if (accepted.Start__c < appt.End__c && accepted.End__c > appt.Start__c) {
                        hasConflict = true;
                        break;
                    }
                }
            }

            if (hasConflict) {
                appt.addError(CONFLICT_ERROR);
            } else {
                if (!acceptedByDoctor.containsKey(appt.Doctor__c)) {
                    acceptedByDoctor.put(appt.Doctor__c, new List<Appointment__c>());
                }
                acceptedByDoctor.get(appt.Doctor__c).add(appt);
            }
        }
    }
}
