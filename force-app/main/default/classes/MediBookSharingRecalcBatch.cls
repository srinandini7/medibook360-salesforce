/**
 * Idempotent batch recalculation job for Wave 4B Doctor Managed Sharing.
 * Reconciles Appointment__Share and Consultation_Note__Share rows for RowCause = Assigned_Doctor__c.
 * Can run org-wide (no-arg constructor) or scoped to specific Doctor__c IDs.
 * Note: Do NOT invoke automatically during deployment; run manually or from DoctorTrigger.
 */
public without sharing class MediBookSharingRecalcBatch implements Database.Batchable<SObject>, Database.Stateful {
    private final Set<Id> doctorIds;
    @TestVisible
    private Integer processedAppointments = 0;

    public MediBookSharingRecalcBatch() {
        this(null);
    }

    public MediBookSharingRecalcBatch(Set<Id> doctorIds) {
        this.doctorIds = (doctorIds == null || doctorIds.isEmpty()) ? null : new Set<Id>(doctorIds);
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        if (doctorIds != null) {
            return Database.getQueryLocator([
                SELECT Id
                FROM Appointment__c
                WHERE Doctor__c IN :doctorIds
                WITH SYSTEM_MODE
            ]);
        }
        return Database.getQueryLocator([
            SELECT Id
            FROM Appointment__c
            WITH SYSTEM_MODE
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Appointment__c> scope) {
        if (scope == null || scope.isEmpty()) {
            return;
        }
        MediBookSharingService.syncAppointmentShares(scope, true);
        processedAppointments += scope.size();
    }

    public void finish(Database.BatchableContext bc) {
        // Reconcile any orphaned Consultation Notes (Appointment__c == null) carrying stale managed shares
        List<Consultation_Note__c> orphanNotes = [
            SELECT Id
            FROM Consultation_Note__c
            WHERE Appointment__c = NULL
            WITH SYSTEM_MODE
            LIMIT 10000
        ];
        if (!orphanNotes.isEmpty()) {
            MediBookSharingService.syncConsultationNoteShares(orphanNotes);
        }
    }
}
