trigger DoctorTrigger on Doctor__c (after update) {
    if (Trigger.isAfter && Trigger.isUpdate) {
        Set<Id> changedDoctorIds = new Set<Id>();
        for (Doctor__c doc : Trigger.new) {
            Doctor__c prev = Trigger.oldMap.get(doc.Id);
            if (prev != null && prev.User__c != doc.User__c) {
                changedDoctorIds.add(doc.Id);
            }
        }
        if (!changedDoctorIds.isEmpty()) {
            MediBookSharingService.handleDoctorUserMappingChange(changedDoctorIds);
        }
    }
}
