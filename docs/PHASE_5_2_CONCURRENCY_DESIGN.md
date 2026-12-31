# MediBook 360 — Phase 5.2 Concurrency Design

```mermaid
flowchart TD
    IN["Incoming Appointment Insert/Update Batch"]
    FLT["Filter blocking statuses (Booked, Checked-in, Completed) & relevant changes"]
    LOCK["SELECT Id FROM Doctor__c WHERE Id IN :doctorIds FOR UPDATE (implied Id order)"]
    LOCKERR{"UNABLE_TO_LOCK_ROW?"}
    RETRY["addError: Retryable schedule lock message"]
    QRY["Query existing active Appointment__c AFTER lock acquired"]
    CHK["Check ExistingStart < NewEnd AND ExistingEnd > NewStart (DB + intra-batch)"]
    SAVE["Accept non-conflicting / addError() conflicting"]

    IN --> FLT --> LOCK --> LOCKERR
    LOCKERR -- "Yes" --> RETRY
    LOCKERR -- "No" --> QRY --> CHK --> SAVE
```

## Guarantees & Limitations

- **Guarantee:** Concurrent transactions booking the same `Doctor__c` are serialized at the database layer via `FOR UPDATE` row locks.
- **Deadlock Mitigation:** Salesforce implies `Id` lock ordering on `FOR UPDATE` queries (note: explicit `ORDER BY Id` is rejected by SOQL when locking rows).
- **Bulk Intra-Batch Safety:** Multiple overlapping appointments for the same doctor inside a single 200-record DML batch are caught using `acceptedByDoctor` in memory.
- **Limitation:** Lock contention under extreme burst concurrency throws `UNABLE_TO_LOCK_ROW`, which is caught and surfaced as a clean retryable `addError()` message rather than a raw exception.
