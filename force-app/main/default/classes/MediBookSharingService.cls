/**
 * Bulk-safe, idempotent Apex Managed Sharing engine for MediBook 360 (Wave 4B).
 * Manages ONLY RowCause = Assigned_Doctor__c shares on Appointment__c and Consultation_Note__c.
 *
 * Security invariants:
 * - Uses without sharing + explicit WITH SYSTEM_MODE on internal share/lookup queries (API 68.0).
 * - Never returns or exposes Patient__c, Contact details, or clinical note content.
 * - Never shares records with unmapped (null) or inactive (IsActive = false) Salesforce Users.
 * - Never attempts to insert redundant Edit shares when targetUserId == record.OwnerId.
 * - Never deletes manual, owner, or unrelated sharing rows.
 */
public without sharing class MediBookSharingService {
    public static final String ROW_CAUSE_ASSIGNED_DOCTOR = 'Assigned_Doctor__c';
    public static final String ACCESS_LEVEL_EDIT = 'Edit';
    private static final Integer INLINE_DOCTOR_SYNC_LIMIT = 200;

    // Captures Consultation_Note__c IDs in before delete (before SetNull clears Appointment__c)
    @TestVisible
    private static Set<Id> pendingOrphanNoteIds = new Set<Id>();

    /**
     * Syncs Assigned_Doctor__c shares for Appointments and optionally cascades to child Consultation Notes.
     */
    public static void syncAppointmentShares(List<Appointment__c> appointments, Boolean cascadeToNotes) {
        if (appointments == null || appointments.isEmpty()) {
            return;
        }
        Set<Id> apptIds = new Set<Id>();
        for (Appointment__c a : appointments) {
            if (a != null && a.Id != null) {
                apptIds.add(a.Id);
            }
        }
        if (apptIds.isEmpty()) {
            return;
        }

        List<Appointment__c> reloaded = [
            SELECT Id, OwnerId, Doctor__c, Doctor__r.User__c, Doctor__r.User__r.IsActive
            FROM Appointment__c
            WHERE Id IN :apptIds
            WITH SYSTEM_MODE
        ];

        Map<Id, Id> desiredUserByAppt = new Map<Id, Id>();
        for (Appointment__c appt : reloaded) {
            Id targetUserId = (appt.Doctor__c != null
                && appt.Doctor__r.User__c != null
                && appt.Doctor__r.User__r.IsActive == true)
                ? appt.Doctor__r.User__c
                : null;
            // Skip OwnerId — platform already grants owner full access and rejects redundant share
            if (targetUserId != null && targetUserId != appt.OwnerId) {
                desiredUserByAppt.put(appt.Id, targetUserId);
            } else {
                desiredUserByAppt.put(appt.Id, null);
            }
        }

        Map<Id, List<Appointment__Share>> existingByParent = new Map<Id, List<Appointment__Share>>();
        for (Appointment__Share sh : [
            SELECT Id, ParentId, UserOrGroupId, AccessLevel, RowCause
            FROM Appointment__Share
            WHERE ParentId IN :apptIds
              AND RowCause = :ROW_CAUSE_ASSIGNED_DOCTOR
            WITH SYSTEM_MODE
        ]) {
            if (!existingByParent.containsKey(sh.ParentId)) {
                existingByParent.put(sh.ParentId, new List<Appointment__Share>());
            }
            existingByParent.get(sh.ParentId).add(sh);
        }

        List<Appointment__Share> toInsert = new List<Appointment__Share>();
        List<Appointment__Share> toDelete = new List<Appointment__Share>();

        for (Id apptId : desiredUserByAppt.keySet()) {
            Id desiredUser = desiredUserByAppt.get(apptId);
            Boolean foundDesired = false;
            List<Appointment__Share> currentRows = existingByParent.get(apptId);
            if (currentRows != null) {
                for (Appointment__Share row : currentRows) {
                    if (desiredUser != null && row.UserOrGroupId == desiredUser && row.AccessLevel == ACCESS_LEVEL_EDIT && !foundDesired) {
                        foundDesired = true;
                    } else {
                        toDelete.add(row);
                    }
                }
            }
            if (desiredUser != null && !foundDesired) {
                toInsert.add(new Appointment__Share(
                    ParentId = apptId,
                    UserOrGroupId = desiredUser,
                    AccessLevel = ACCESS_LEVEL_EDIT,
                    RowCause = ROW_CAUSE_ASSIGNED_DOCTOR
                ));
            }
        }

        if (!toDelete.isEmpty()) {
            Database.delete(toDelete, false);
        }
        if (!toInsert.isEmpty()) {
            Database.insert(toInsert, false);
        }

        if (cascadeToNotes) {
            syncConsultationNoteSharesByAppointmentIds(apptIds);
        }
    }

    /**
     * Captures child Consultation_Note__c IDs BEFORE Appointment__c deletion clears the SetNull Lookup.
     */
    public static void captureChildNotesBeforeAppointmentDelete(Set<Id> deletedApptIds) {
        if (deletedApptIds == null || deletedApptIds.isEmpty()) {
            return;
        }
        for (Consultation_Note__c cn : [
            SELECT Id
            FROM Consultation_Note__c
            WHERE Appointment__c IN :deletedApptIds
            WITH SYSTEM_MODE
        ]) {
            pendingOrphanNoteIds.add(cn.Id);
        }
    }

    /**
     * Removes stale Assigned_Doctor__c shares from notes orphaned by Appointment__c deletion.
     */
    public static void cleanupOrphanedNoteSharesAfterAppointmentDelete() {
        if (pendingOrphanNoteIds.isEmpty()) {
            return;
        }
        Set<Id> noteIds = new Set<Id>(pendingOrphanNoteIds);
        pendingOrphanNoteIds.clear();
        removeAllManagedNoteShares(noteIds);
    }

    /**
     * Syncs Assigned_Doctor__c shares for all Consultation Notes linked to the specified Appointments.
     */
    public static void syncConsultationNoteSharesByAppointmentIds(Set<Id> apptIds) {
        if (apptIds == null || apptIds.isEmpty()) {
            return;
        }
        List<Consultation_Note__c> notes = [
            SELECT Id
            FROM Consultation_Note__c
            WHERE Appointment__c IN :apptIds
            WITH SYSTEM_MODE
        ];
        if (!notes.isEmpty()) {
            syncConsultationNoteShares(notes);
        }
    }

    /**
     * Syncs Assigned_Doctor__c shares for Consultation Notes via Appointment__r.Doctor__r.User__c.
     */
    public static void syncConsultationNoteShares(List<Consultation_Note__c> notes) {
        if (notes == null || notes.isEmpty()) {
            return;
        }
        Set<Id> noteIds = new Set<Id>();
        for (Consultation_Note__c n : notes) {
            if (n != null && n.Id != null) {
                noteIds.add(n.Id);
            }
        }
        if (noteIds.isEmpty()) {
            return;
        }

        List<Consultation_Note__c> reloaded = [
            SELECT Id, OwnerId, Appointment__c,
                   Appointment__r.Doctor__c,
                   Appointment__r.Doctor__r.User__c,
                   Appointment__r.Doctor__r.User__r.IsActive
            FROM Consultation_Note__c
            WHERE Id IN :noteIds
            WITH SYSTEM_MODE
        ];

        Map<Id, Id> desiredUserByNote = new Map<Id, Id>();
        for (Consultation_Note__c note : reloaded) {
            Id targetUserId = (note.Appointment__c != null
                && note.Appointment__r.Doctor__c != null
                && note.Appointment__r.Doctor__r.User__c != null
                && note.Appointment__r.Doctor__r.User__r.IsActive == true)
                ? note.Appointment__r.Doctor__r.User__c
                : null;
            if (targetUserId != null && targetUserId != note.OwnerId) {
                desiredUserByNote.put(note.Id, targetUserId);
            } else {
                desiredUserByNote.put(note.Id, null);
            }
        }

        Map<Id, List<Consultation_Note__Share>> existingByParent = new Map<Id, List<Consultation_Note__Share>>();
        for (Consultation_Note__Share sh : [
            SELECT Id, ParentId, UserOrGroupId, AccessLevel, RowCause
            FROM Consultation_Note__Share
            WHERE ParentId IN :noteIds
              AND RowCause = :ROW_CAUSE_ASSIGNED_DOCTOR
            WITH SYSTEM_MODE
        ]) {
            if (!existingByParent.containsKey(sh.ParentId)) {
                existingByParent.put(sh.ParentId, new List<Consultation_Note__Share>());
            }
            existingByParent.get(sh.ParentId).add(sh);
        }

        List<Consultation_Note__Share> toInsert = new List<Consultation_Note__Share>();
        List<Consultation_Note__Share> toDelete = new List<Consultation_Note__Share>();

        for (Id noteId : desiredUserByNote.keySet()) {
            Id desiredUser = desiredUserByNote.get(noteId);
            Boolean foundDesired = false;
            List<Consultation_Note__Share> currentRows = existingByParent.get(noteId);
            if (currentRows != null) {
                for (Consultation_Note__Share row : currentRows) {
                    if (desiredUser != null && row.UserOrGroupId == desiredUser && row.AccessLevel == ACCESS_LEVEL_EDIT && !foundDesired) {
                        foundDesired = true;
                    } else {
                        toDelete.add(row);
                    }
                }
            }
            if (desiredUser != null && !foundDesired) {
                toInsert.add(new Consultation_Note__Share(
                    ParentId = noteId,
                    UserOrGroupId = desiredUser,
                    AccessLevel = ACCESS_LEVEL_EDIT,
                    RowCause = ROW_CAUSE_ASSIGNED_DOCTOR
                ));
            }
        }

        if (!toDelete.isEmpty()) {
            Database.delete(toDelete, false);
        }
        if (!toInsert.isEmpty()) {
            Database.insert(toInsert, false);
        }
    }

    /**
     * Handles Doctor__c.User__c mapping changes cleanly:
     * syncs inline when affected appointment count <= 200; otherwise enqueues scoped batch recalc.
     */
    public static void handleDoctorUserMappingChange(Set<Id> changedDoctorIds) {
        if (changedDoctorIds == null || changedDoctorIds.isEmpty()) {
            return;
        }
        Integer apptCount = [
            SELECT COUNT()
            FROM Appointment__c
            WHERE Doctor__c IN :changedDoctorIds
            WITH SYSTEM_MODE
        ];
        if (apptCount == 0) {
            return;
        }
        if (apptCount <= INLINE_DOCTOR_SYNC_LIMIT) {
            List<Appointment__c> appts = [
                SELECT Id
                FROM Appointment__c
                WHERE Doctor__c IN :changedDoctorIds
                WITH SYSTEM_MODE
            ];
            syncAppointmentShares(appts, true);
        } else if (!System.isBatch() && !System.isFuture()) {
            Database.executeBatch(new MediBookSharingRecalcBatch(changedDoctorIds), 200);
        }
    }

    private static void removeAllManagedNoteShares(Set<Id> noteIds) {
        if (noteIds == null || noteIds.isEmpty()) {
            return;
        }
        List<Consultation_Note__Share> staleShares = [
            SELECT Id
            FROM Consultation_Note__Share
            WHERE ParentId IN :noteIds
              AND RowCause = :ROW_CAUSE_ASSIGNED_DOCTOR
            WITH SYSTEM_MODE
        ];
        if (!staleShares.isEmpty()) {
            Database.delete(staleShares, false);
        }
    }
}
