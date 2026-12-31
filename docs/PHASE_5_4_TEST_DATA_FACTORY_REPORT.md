# MediBook 360 — Phase 5.4 TestDataFactory Report

Extended `TestDataFactory.cls` cleanly (preserving all Phase 5.1 methods) with:
- `createInvoice(...)` — skips `Invoice_Number__c` when blank (pending FLS approval) and skips read-only formula/roll-up fields (`Subtotal__c`, `Net_Payable__c`, `Balance_Due__c`).
- `createInvoiceLine(...)` — skips `Line_Item_Code__c` when blank and read-only `Line_Total__c`.
- `createPayment(...)` — skips optional `Status__c` when blank (defaults to `Pending`).
- `createPlatformTestUser(...)` — creates isolated `Standard Platform User` strictly inside `@IsTest` (consumes **0** real licenses).
