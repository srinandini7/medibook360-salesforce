# MediBook 360 — Phase 11.2 Rollback Plan

1. **Permission Set / FLS Rollback:** Redeploy Phase 3 baseline Permission Set XML from Git commit `22ee454` (no destructive changes needed).
2. **OWD Rollback:** If legitimate staff lose access after tightening OWD, temporarily revert affected object OWD via Setup → Sharing Settings, fix sharing rule/Apex share, then re-apply `Private`.
3. **Apex Sharing Rollback:** Guard share creation behind a Custom Metadata / kill switch or deactivate the `after insert`/`after update` trigger branch.
4. **Data Safety:** Zero records deleted during rollback or forward deployment.
