# MediBook 360 — Phase 5.3 REST API Design & Workbench/Postman Guide

**Endpoint:** `POST /services/apexrest/lab-results/`  
**Class:** `LabResultResource` (`@RestResource(urlMapping='/lab-results/*')`)  
**Content-Type:** `application/json`  
**Authentication:** Salesforce OAuth 2.0 Bearer Token (no custom passwords/keys)

## HTTP Status Codes

| Status | Meaning |
| :---: | :--- |
| **200** | All submitted results updated to `Result Ready` |
| **207** | Valid JSON batch with one or more item-level errors (missing ref, duplicate ref, `Cancelled` order, invalid item field) |
| **400** | Malformed JSON, empty body, non-array top-level, empty array, or `> 200` items |
| **403** | Authenticated user lacks required `Lab_Order__c` CRUD/FLS permissions |
| **500** | Unexpected internal server error (safe generic message) |

## Examples

### Full Success (`200`)
```json
// Request
[
  {
    "externalLabReference": "LOR-1001",
    "resultValue": "5.8",
    "referenceRange": "4.0 - 6.0",
    "resultTime": "2026-12-29T10:30:00Z"
  }
]
// Response (HTTP 200)
{
  "total": 1,
  "succeeded": 1,
  "failed": 0,
  "results": [
    {
      "externalLabReference": "LOR-1001",
      "status": "updated",
      "message": "Lab result updated successfully."
    }
  ]
}
```

### Partial Success (`207`)
```json
// Request
[
  { "externalLabReference": "LOR-1001", "resultValue": "5.8", "referenceRange": "4.0 - 6.0", "resultTime": "2026-12-29T10:30:00Z" },
  { "externalLabReference": "LOR-MISSING", "resultValue": "1.0", "referenceRange": "0.5 - 2.0", "resultTime": "2026-12-29T10:30:00Z" }
]
// Response (HTTP 207)
{
  "total": 2,
  "succeeded": 1,
  "failed": 1,
  "results": [
    { "externalLabReference": "LOR-1001", "status": "updated", "message": "Lab result updated successfully." },
    { "externalLabReference": "LOR-MISSING", "status": "error", "message": "Lab Order not found." }
  ]
}
```

### Malformed Request (`400`)
```json
// Request: [] or invalid JSON
// Response (HTTP 400)
{
  "total": 0,
  "succeeded": 0,
  "failed": 1,
  "results": [
    { "externalLabReference": null, "status": "error", "message": "Request array must contain at least 1 lab result." }
  ]
}
```

## Workbench REST Explorer / Postman Testing

1. **Workbench:** Login to `https://workbench.developerforce.com` (Production, API `68.0`) → `utilities` → `REST Explorer` → choose `POST` → URI `/services/apexrest/lab-results/` → paste JSON array → `Execute`.
2. **Postman:** Authenticate via Salesforce OAuth 2.0 (Connected App / External Client App) → set header `Authorization: Bearer <token>` and `Content-Type: application/json` → `POST https://<instance>.my.salesforce.com/services/apexrest/lab-results/`.
*(Never store real OAuth tokens or credentials in Git or docs.)*
