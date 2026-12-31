# MediBook 360 — Phase 5.5 Component API Reference

| Property | Decorator | Flow Role | Type | Default | Description |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `doctorId` | `@api` | `inputOnly` | `String` | — | `Doctor__c` Id (falls back to `recordId` on Record Pages) |
| `recordId` | `@api` | Record Page | `Id` | — | Auto-injected on `Doctor__c` Record Page |
| `appointmentType` | `@api` | `inputOnly` | `String` | `'New'` | `New`, `Follow-up`, or `Teleconsultation` |
| `mode` | `@api` | `inputOnly` | `String` | `'flow'` | `'flow'` (selectable) or `'readonly'` (view-only) |
| `selectedSlotStart` | `@api` | `outputOnly` | `DateTime` | `null` | ISO DateTime string from `SlotService.SlotOption.slotStart` |

- **Events:** `FlowAttributeChangeEvent('selectedSlotStart', value)`
- **Public Method:** `@api validate()` → `{ isValid: Boolean, errorMessage?: String }`
