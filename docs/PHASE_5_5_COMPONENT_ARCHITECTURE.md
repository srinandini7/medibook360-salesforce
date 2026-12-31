# MediBook 360 — Phase 5.5 Component Architecture

```mermaid
flowchart LR
    FLOW["Screen Flow (lightning__FlowScreen)"] --> LWC["slotPicker LWC"]
    REC["Doctor__c Record Page (mode=readonly)"] --> LWC
    LWC -- "@wire getAvailableSlots" --> APEX["SlotService (Apex, WITH USER_MODE)"]
    APEX --> DB["Doctor_Schedule__c & Appointment__c"]
    LWC -- "FlowAttributeChangeEvent('selectedSlotStart')" --> FLOW
```

- **MVC Mapping:** View = `slotPicker.html` / `slotPicker.css`; Controller = `slotPicker.js` + `SlotService.cls`; Model = `Doctor_Schedule__c` & `Appointment__c`.
- **Single Source of Truth:** Zero slot calculation logic duplicated in JavaScript.
