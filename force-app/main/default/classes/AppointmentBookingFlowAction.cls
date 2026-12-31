/**
 * Flow-invocable booking facade connecting MediBook_Appointment_Booking Screen Flow
 * and slotPicker LWC to the existing AppointmentTrigger / AppointmentBookingService.
 * Performs independent server-side relationship and horizon validation before persisting.
 */
public with sharing class AppointmentBookingFlowAction {
    public class BookingRequest {
        @InvocableVariable(label='Hospital Id' required=true)
        public Id hospitalId;

        @InvocableVariable(label='Department Id' required=true)
        public Id departmentId;

        @InvocableVariable(label='Doctor Id' required=true)
        public Id doctorId;

        @InvocableVariable(label='Patient Contact Id' required=true)
        public Id patientId;

        @InvocableVariable(label='Appointment Type' required=true)
        public String appointmentType;

        @InvocableVariable(label='Selected Slot Start' required=true)
        public Datetime selectedSlotStart;

        @InvocableVariable(label='Reason for Visit' required=false)
        public String reasonForVisit;
    }

    public class BookingResult {
        @InvocableVariable(label='Success')
        public Boolean success;

        @InvocableVariable(label='Appointment Id')
        public Id appointmentId;

        @InvocableVariable(label='Error Message')
        public String errorMessage;

        public BookingResult(Boolean success, Id appointmentId, String errorMessage) {
            this.success = success;
            this.appointmentId = appointmentId;
            this.errorMessage = errorMessage;
        }
    }

    @InvocableMethod(
        label='Book MediBook Appointment'
        description='Validates hospital/department/doctor relationships, slot window, and delegates concurrency-safe booking to AppointmentTrigger.'
    )
    public static List<BookingResult> bookAppointments(List<BookingRequest> requests) {
        List<BookingResult> results = new List<BookingResult>();
        if (requests == null || requests.isEmpty()) {
            return results;
        }

        Set<Id> deptIds = new Set<Id>();
        Set<Id> docIds = new Set<Id>();
        for (BookingRequest req : requests) {
            if (req.departmentId != null) {
                deptIds.add(req.departmentId);
            }
            if (req.doctorId != null) {
                docIds.add(req.doctorId);
            }
        }

        Map<Id, Department__c> deptMap = deptIds.isEmpty()
            ? new Map<Id, Department__c>()
            : new Map<Id, Department__c>([
                SELECT Id, Hospital__c
                FROM Department__c
                WHERE Id IN :deptIds
                WITH USER_MODE
            ]);

        Map<Id, Doctor__c> docMap = docIds.isEmpty()
            ? new Map<Id, Doctor__c>()
            : new Map<Id, Doctor__c>([
                SELECT Id, Department__c, Active__c, Slot_Length_in_Minutes__c
                FROM Doctor__c
                WHERE Id IN :docIds
                WITH USER_MODE
            ]);

        List<Appointment__c> toInsert = new List<Appointment__c>();
        List<Integer> insertIndexes = new List<Integer>();
        Datetime nowDt = Datetime.now();
        Datetime maxDt = nowDt.addDays(MediBookConstants.MAX_BOOKING_DAYS_AHEAD + 1);

        for (Integer i = 0; i < requests.size(); i++) {
            BookingRequest req = requests[i];
            results.add(null);

            String err = validateRequest(req, deptMap, docMap, nowDt, maxDt);
            if (err != null) {
                results[i] = new BookingResult(false, null, err);
                continue;
            }

            Doctor__c doc = docMap.get(req.doctorId);
            Integer duration = (doc.Slot_Length_in_Minutes__c != null && doc.Slot_Length_in_Minutes__c > 0)
                ? Integer.valueOf(doc.Slot_Length_in_Minutes__c)
                : MediBookConstants.DEFAULT_SLOT_MINUTES;

            Appointment__c appt = new Appointment__c(
                Doctor__c = req.doctorId,
                Patient__c = req.patientId,
                Start__c = req.selectedSlotStart,
                End__c = req.selectedSlotStart.addMinutes(duration),
                Type__c = req.appointmentType,
                Status__c = MediBookConstants.APPT_STATUS_BOOKED,
                Reason_for_Visit__c = req.reasonForVisit
            );
            // Set optional Phase 3 lookups only when the running user has FLS create access
            if (Appointment__c.Hospital__c.getDescribe().isCreateable()) {
                appt.Hospital__c = req.hospitalId;
            }
            if (Appointment__c.Department__c.getDescribe().isCreateable()) {
                appt.Department__c = req.departmentId;
            }
            toInsert.add(appt);
            insertIndexes.add(i);
        }

        if (!toInsert.isEmpty()) {
            // Persists through AppointmentTrigger -> AppointmentBookingService (FOR UPDATE + overlap validation)
            Database.SaveResult[] saveResults = Database.insert(toInsert, false, AccessLevel.USER_MODE);
            for (Integer i = 0; i < saveResults.size(); i++) {
                Integer idx = insertIndexes[i];
                if (saveResults[i].isSuccess()) {
                    results[idx] = new BookingResult(true, saveResults[i].getId(), null);
                } else {
                    String msg = saveResults[i].getErrors().isEmpty()
                        ? 'Unable to book the appointment. Please try another slot.'
                        : saveResults[i].getErrors()[0].getMessage();
                    results[idx] = new BookingResult(false, null, msg);
                }
            }
        }
        return results;
    }

    private static String validateRequest(
        BookingRequest req,
        Map<Id, Department__c> deptMap,
        Map<Id, Doctor__c> docMap,
        Datetime nowDt,
        Datetime maxDt
    ) {
        if (req == null) {
            return 'Booking request cannot be empty.';
        }
        if (req.hospitalId == null || req.departmentId == null || req.doctorId == null || req.patientId == null) {
            return 'Hospital, Department, Doctor, and Patient are all required.';
        }
        if (req.selectedSlotStart == null) {
            return 'Please select an available appointment slot.';
        }
        if (req.selectedSlotStart < nowDt) {
            return 'Cannot book an appointment in the past.';
        }
        if (req.selectedSlotStart > maxDt) {
            return 'Appointments can only be booked up to 30 days in advance.';
        }
        if (req.appointmentType != MediBookConstants.APPT_TYPE_NEW
            && req.appointmentType != MediBookConstants.APPT_TYPE_FOLLOW_UP
            && req.appointmentType != MediBookConstants.APPT_TYPE_TELECONSULTATION) {
            return 'Unsupported appointment type.';
        }
        Department__c dept = deptMap.get(req.departmentId);
        if (dept == null || dept.Hospital__c != req.hospitalId) {
            return 'Selected department does not belong to the selected hospital.';
        }
        Doctor__c doc = docMap.get(req.doctorId);
        if (doc == null || doc.Active__c != true) {
            return 'Selected doctor is not active.';
        }
        if (doc.Department__c != req.departmentId) {
            return 'Selected doctor does not belong to the selected department.';
        }
        return null;
    }
}
