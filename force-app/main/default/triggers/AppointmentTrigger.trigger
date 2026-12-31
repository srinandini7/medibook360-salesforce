trigger AppointmentTrigger on Appointment__c (
    before insert,
    before update,
    before delete,
    after insert,
    after update,
    after delete,
    after undelete
) {
    if (Trigger.isBefore && Trigger.isInsert) {
        AppointmentTriggerHandler.beforeInsert(Trigger.new);
    } else if (Trigger.isBefore && Trigger.isUpdate) {
        AppointmentTriggerHandler.beforeUpdate(Trigger.new, Trigger.oldMap);
    } else if (Trigger.isBefore && Trigger.isDelete) {
        AppointmentTriggerHandler.beforeDelete(Trigger.oldMap);
    } else if (Trigger.isAfter && Trigger.isInsert) {
        AppointmentTriggerHandler.afterInsert(Trigger.new);
    } else if (Trigger.isAfter && Trigger.isUpdate) {
        AppointmentTriggerHandler.afterUpdate(Trigger.new, Trigger.oldMap);
    } else if (Trigger.isAfter && Trigger.isDelete) {
        AppointmentTriggerHandler.afterDelete();
    } else if (Trigger.isAfter && Trigger.isUndelete) {
        AppointmentTriggerHandler.afterUndelete(Trigger.new);
    }
}
