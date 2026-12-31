/**
 * Narrow privileged occupancy query boundary for SEC-AUD-01 and SEC-AUD-02.
 * Runs without sharing ONLY to lock Doctor__c rows and fetch non-PII (Start__c, End__c)
 * time windows across all Appointment__c record owners under Private OWD.
 *
 * Security invariants:
 * - Never queries or returns Patient__c, Contact details, Consultation Notes, or Appointment IDs.
 * - Never exposes raw SObject records to callers.
 */
public without sharing class MediBookOccupancyHelper {
    public class TimeWindow {
        public Datetime startDt;
        public Datetime endDt;

        public TimeWindow(Datetime startDt, Datetime endDt) {
            this.startDt = startDt;
            this.endDt = endDt;
        }
    }

    public static List<Doctor__c> lockDoctors(Set<Id> doctorIds) {
        if (doctorIds == null || doctorIds.isEmpty()) {
            return new List<Doctor__c>();
        }
        return [
            SELECT Id
            FROM Doctor__c
            WHERE Id IN :doctorIds
            WITH SYSTEM_MODE
            FOR UPDATE
        ];
    }

    public static Map<Id, List<TimeWindow>> getBlockingWindowsByDoctor(
        Set<Id> doctorIds,
        Set<String> blockingStatuses,
        Datetime minStart,
        Datetime maxEnd,
        Set<Id> excludeIds
    ) {
        Map<Id, List<TimeWindow>> windowsByDoctor = new Map<Id, List<TimeWindow>>();
        if (doctorIds == null || doctorIds.isEmpty() || blockingStatuses == null || blockingStatuses.isEmpty()) {
            return windowsByDoctor;
        }
        Set<Id> safeExclude = (excludeIds == null) ? new Set<Id>() : excludeIds;
        for (Appointment__c existing : [
            SELECT Doctor__c, Start__c, End__c
            FROM Appointment__c
            WHERE Doctor__c IN :doctorIds
              AND Status__c IN :blockingStatuses
              AND Start__c < :maxEnd
              AND End__c > :minStart
              AND Id NOT IN :safeExclude
            WITH SYSTEM_MODE
        ]) {
            if (!windowsByDoctor.containsKey(existing.Doctor__c)) {
                windowsByDoctor.put(existing.Doctor__c, new List<TimeWindow>());
            }
            windowsByDoctor.get(existing.Doctor__c).add(new TimeWindow(existing.Start__c, existing.End__c));
        }
        return windowsByDoctor;
    }

    public static List<TimeWindow> getOccupiedWindows(
        Id doctorId,
        Set<String> blockingStatuses,
        Datetime dayStart,
        Datetime dayEnd
    ) {
        List<TimeWindow> windows = new List<TimeWindow>();
        if (doctorId == null || blockingStatuses == null || blockingStatuses.isEmpty()) {
            return windows;
        }
        for (Appointment__c appt : [
            SELECT Start__c, End__c
            FROM Appointment__c
            WHERE Doctor__c = :doctorId
              AND Status__c IN :blockingStatuses
              AND Start__c < :dayEnd
              AND End__c > :dayStart
            WITH SYSTEM_MODE
            ORDER BY Start__c
        ]) {
            windows.add(new TimeWindow(appt.Start__c, appt.End__c));
        }
        return windows;
    }
}
