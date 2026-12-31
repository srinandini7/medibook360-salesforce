# MediBook 360 — Phase 5.8 Debugging Workflow

Since no separate sandbox/scratch org is connected and `MediBook360Org` must remain free of intentional defects, debugging evidence uses **real historical dry-run validation failures** captured during Phase 5.2 plus the live regression run (`707gK00001IFXPR`).

## Standard Salesforce Debugging Workflow (For Trainer Bug Pack When Supplied)

1. Deploy bug pack to a safe test org / sandbox using `sf project deploy start --dry-run` first.
2. Enable Trace Flag (`Setup → Debug Logs`) with `Apex Code: FINEST`, `SOQL: INFO`, `Database: INFO`, `Workflow: INFO`.
3. Reproduce the symptom and retrieve log via `sf apex get log --log-id <id> --target-org MediBook360Org`.
4. Inspect timeline, SOQL/DML counts, and Flow interview steps in Developer Console **Log Inspector / Execution Overview** or **Flow Builder Debug**.
5. Map the failure to the exact **Order of Execution** step, fix root cause, and run targeted + regression Apex tests.
