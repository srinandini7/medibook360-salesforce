/**
 * Centralized WITH USER_MODE selector methods for MediBook 360 core objects.
 */
public with sharing class MediBookSelectors {
    public static List<Hospital__c> getHospitalsByCode(Set<String> hospitalCodes) {
        if (hospitalCodes == null || hospitalCodes.isEmpty()) {
            return new List<Hospital__c>();
        }
        return [
            SELECT Id, Name, Hospital_Code__c, Country__c, State__c, Phone__c
            FROM Hospital__c
            WHERE Hospital_Code__c IN :hospitalCodes
            WITH USER_MODE
            ORDER BY Hospital_Code__c
        ];
    }

    public static List<Doctor__c> getDoctorsById(Set<Id> doctorIds) {
        if (doctorIds == null || doctorIds.isEmpty()) {
            return new List<Doctor__c>();
        }
        return [
            SELECT Id, Name, Medical_Registration_Number__c, Department__c,
                   Specialisation__c, Consultation_Fee__c, Follow_up_Fee__c,
                   Slot_Length_in_Minutes__c, Active__c, User__c
            FROM Doctor__c
            WHERE Id IN :doctorIds
            WITH USER_MODE
        ];
    }

    public static List<Doctor_Schedule__c> getSchedulesForDoctorAndDay(Id doctorId, String dayOfWeek) {
        if (doctorId == null || String.isBlank(dayOfWeek)) {
            return new List<Doctor_Schedule__c>();
        }
        return [
            SELECT Id, Name, Schedule_External_ID__c, Doctor__c, Day_of_Week__c,
                   Start_Time__c, End_Time__c, Break_Start__c, Break_End__c
            FROM Doctor_Schedule__c
            WHERE Doctor__c = :doctorId
              AND Day_of_Week__c = :dayOfWeek
            WITH USER_MODE
            ORDER BY Start_Time__c
        ];
    }

    public static Map<String, Lab_Order__c> getLabOrdersByExternalRef(Set<String> externalRefs) {
        Map<String, Lab_Order__c> result = new Map<String, Lab_Order__c>();
        if (externalRefs == null || externalRefs.isEmpty()) {
            return result;
        }
        for (Lab_Order__c ord : [
            SELECT Id, External_Lab_Reference__c, Status__c, Result_Value__c,
                   Reference_Range__c, Result_Received_At__c, Appointment__c, Lab_Test__c
            FROM Lab_Order__c
            WHERE External_Lab_Reference__c IN :externalRefs
            WITH USER_MODE
        ]) {
            result.put(ord.External_Lab_Reference__c, ord);
        }
        return result;
    }
}
