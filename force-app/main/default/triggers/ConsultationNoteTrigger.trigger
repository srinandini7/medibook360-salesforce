trigger ConsultationNoteTrigger on Consultation_Note__c (after insert, after update, after undelete) {
    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUndelete)) {
        MediBookSharingService.syncConsultationNoteShares(Trigger.new);
    } else if (Trigger.isAfter && Trigger.isUpdate) {
        List<Consultation_Note__c> affected = new List<Consultation_Note__c>();
        for (Consultation_Note__c note : Trigger.new) {
            Consultation_Note__c prev = Trigger.oldMap.get(note.Id);
            if (prev == null || prev.Appointment__c != note.Appointment__c || prev.OwnerId != note.OwnerId) {
                affected.add(note);
            }
        }
        if (!affected.isEmpty()) {
            MediBookSharingService.syncConsultationNoteShares(affected);
        }
    }
}
