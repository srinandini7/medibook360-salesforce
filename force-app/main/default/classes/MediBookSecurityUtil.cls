/**
 * Shared CRUD/FLS enforcement helpers for MediBook 360.
 */
public with sharing class MediBookSecurityUtil {
    public static List<SObject> stripInaccessible(AccessType accessType, List<SObject> records) {
        if (records == null || records.isEmpty()) {
            return new List<SObject>();
        }
        SObjectAccessDecision decision = Security.stripInaccessible(accessType, records);
        return decision.getRecords();
    }

    public static void ensureReadable(Schema.SObjectType sObjectType) {
        if (!sObjectType.getDescribe().isAccessible()) {
            throw new MediBookException('Insufficient read permission for ' + sObjectType.getDescribe().getName());
        }
    }

    public static void ensureCreateable(Schema.SObjectType sObjectType) {
        if (!sObjectType.getDescribe().isCreateable()) {
            throw new MediBookException('Insufficient create permission for ' + sObjectType.getDescribe().getName());
        }
    }

    public static void ensureUpdateable(Schema.SObjectType sObjectType) {
        if (!sObjectType.getDescribe().isUpdateable()) {
            throw new MediBookException('Insufficient edit permission for ' + sObjectType.getDescribe().getName());
        }
    }
}
