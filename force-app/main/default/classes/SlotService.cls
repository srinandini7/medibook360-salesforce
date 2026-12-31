/**
 * Availability and slot calculation engine for MediBook 360 (US-04).
 * Uses recurring Doctor_Schedule__c windows, excludes breaks and active overlapping appointments,
 * enforces a 30-day navigation horizon, and never exposes patient PII.
 */
public with sharing class SlotService {
    public class SlotOption {
        @AuraEnabled public Datetime slotStart { get; set; }
        @AuraEnabled public Datetime slotEnd { get; set; }
        @AuraEnabled public String label { get; set; }
        @AuraEnabled public String period { get; set; } // Morning, Afternoon, Evening
        @AuraEnabled public Boolean available { get; set; }
        @AuraEnabled public Id doctorId { get; set; }
        @AuraEnabled public String message { get; set; }

        public SlotOption(Datetime slotStart, Datetime slotEnd, Id doctorId) {
            this.slotStart = slotStart;
            this.slotEnd = slotEnd;
            this.doctorId = doctorId;
            this.available = true;
            this.label = slotStart.format('h:mm a');
            Integer hour = slotStart.hour();
            if (hour < 12) {
                this.period = 'Morning';
            } else if (hour < 17) {
                this.period = 'Afternoon';
            } else {
                this.period = 'Evening';
            }
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<SlotOption> getAvailableSlots(Id doctorId, Date targetDate, String appointmentType) {
        List<SlotOption> slots = new List<SlotOption>();
        if (doctorId == null || targetDate == null) {
            return slots;
        }

        Date todayDate = Date.today();
        if (targetDate < todayDate || targetDate > todayDate.addDays(MediBookConstants.MAX_BOOKING_DAYS_AHEAD)) {
            return slots;
        }

        List<Doctor__c> doctors = MediBookSelectors.getDoctorsById(new Set<Id>{ doctorId });
        if (doctors.isEmpty() || doctors[0].Active__c != true) {
            return slots;
        }

        Doctor__c doc = doctors[0];
        Integer slotMinutes = (doc.Slot_Length_in_Minutes__c != null && doc.Slot_Length_in_Minutes__c > 0)
            ? Integer.valueOf(doc.Slot_Length_in_Minutes__c)
            : MediBookConstants.DEFAULT_SLOT_MINUTES;

        // Follow-up appointments still honor configured duration; guard invalid types cleanly
        if (String.isNotBlank(appointmentType)
            && appointmentType != MediBookConstants.APPT_TYPE_NEW
            && appointmentType != MediBookConstants.APPT_TYPE_FOLLOW_UP
            && appointmentType != MediBookConstants.APPT_TYPE_TELECONSULTATION) {
            throw new MediBookException('Unsupported appointment type: ' + appointmentType);
        }

        Datetime dayStart = Datetime.newInstance(targetDate, Time.newInstance(0, 0, 0, 0));
        Datetime dayEnd = dayStart.addDays(1);
        String dayOfWeek = dayStart.format('EEEE');

        List<Doctor_Schedule__c> schedules = MediBookSelectors.getSchedulesForDoctorAndDay(doctorId, dayOfWeek);
        if (schedules.isEmpty()) {
            return slots;
        }

        // Fetch ONLY non-PII occupied time windows via narrow without sharing helper
        // so availability reflects all owners' blocking appointments under Private Appointment__c OWD.
        List<MediBookOccupancyHelper.TimeWindow> occupiedWindows =
            MediBookOccupancyHelper.getOccupiedWindows(doctorId, getBlockingStatuses(), dayStart, dayEnd);

        Datetime nowDt = Datetime.now();
        for (Doctor_Schedule__c sch : schedules) {
            if (sch.Start_Time__c == null || sch.End_Time__c == null || sch.End_Time__c <= sch.Start_Time__c) {
                continue;
            }
            Datetime cursor = Datetime.newInstance(targetDate, sch.Start_Time__c);
            Datetime windowEnd = Datetime.newInstance(targetDate, sch.End_Time__c);
            Datetime breakStartDt = (sch.Break_Start__c != null) ? Datetime.newInstance(targetDate, sch.Break_Start__c) : null;
            Datetime breakEndDt = (sch.Break_End__c != null) ? Datetime.newInstance(targetDate, sch.Break_End__c) : null;

            while (cursor.addMinutes(slotMinutes) <= windowEnd) {
                Datetime candidateEnd = cursor.addMinutes(slotMinutes);
                if (cursor >= nowDt
                    && !overlapsBreak(cursor, candidateEnd, breakStartDt, breakEndDt)
                    && !overlapsExisting(cursor, candidateEnd, occupiedWindows)) {
                    slots.add(new SlotOption(cursor, candidateEnd, doctorId));
                }
                cursor = candidateEnd;
            }
        }
        return slots;
    }

    public static Set<String> getBlockingStatuses() {
        return new Set<String>{
            MediBookConstants.APPT_STATUS_BOOKED,
            MediBookConstants.APPT_STATUS_CHECKED_IN,
            MediBookConstants.APPT_STATUS_COMPLETED
        };
    }

    private static Boolean overlapsBreak(Datetime startDt, Datetime endDt, Datetime breakStartDt, Datetime breakEndDt) {
        if (breakStartDt == null || breakEndDt == null || breakEndDt <= breakStartDt) {
            return false;
        }
        return startDt < breakEndDt && endDt > breakStartDt;
    }

    private static Boolean overlapsExisting(Datetime startDt, Datetime endDt, List<MediBookOccupancyHelper.TimeWindow> existing) {
        for (MediBookOccupancyHelper.TimeWindow win : existing) {
            if (win.startDt != null && win.endDt != null && win.startDt < endDt && win.endDt > startDt) {
                return true;
            }
        }
        return false;
    }
}
