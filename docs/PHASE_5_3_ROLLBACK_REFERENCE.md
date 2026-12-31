# MediBook 360 — Phase 5.3 Rollback Reference

- **Git Baseline Before Phase 5.3:** Commit `e6d0b71` on branch `phase-3-option-a-deployment`.
- **Safe Non-Destructive Rollback:** Revoke Apex Class access to `LabResultResource` from integration users/permission sets to immediately disable the endpoint without deleting code or data.
- Never use `destructiveChanges.xml` or delete `Lab_Order__c` / `Contact` records.
