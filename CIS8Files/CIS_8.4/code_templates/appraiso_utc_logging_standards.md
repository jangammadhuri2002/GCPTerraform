# Appraiso UTC Logging & Time Standards
## Mandatory Developer Guidelines for CIS Safeguard 8.4 Compliance

Every microservice, Cloud Run API, background worker, and script in Appraiso must adhere to **Universal Coordinated Time (UTC)** in **ISO 8601 format** (`YYYY-MM-DDTHH:MM:SS.sssZ`).

---

### 1. Python (Cloud Run Backend & AI Services)

```python
from datetime import datetime, timezone

# ❌ NON-COMPLIANT (Uses local machine time or timezone-naive timestamp):
bad_timestamp = datetime.now().isoformat()
bad_audit_log = {"event": "USER_LOGIN", "time": str(datetime.now())}

# ✅ COMPLIANT (Enforces UTC and 'Z' ISO 8601 standard):
utc_now = datetime.now(timezone.utc)
compliant_iso_timestamp = utc_now.isoformat()  # e.g., '2026-11-10T14:15:30.123456+00:00'

# Standard Appraiso Audit Log Envelope:
audit_payload = {
    "event_id": "EVT-89211",
    "event_name": "VEHICLE_VALUATION_PROCESSED",
    "timestamp_utc": compliant_iso_timestamp,
    "user_id": "appraiser@dealer.com",
    "vin": "WAUZZZF28HA000000"
}
```

---

### 2. Node.js / TypeScript (Frontend API & Webhook Services)

```typescript
// ❌ NON-COMPLIANT (Uses local system clock string):
const badTime = new Date().toString();
const badLocal = new Date().toLocaleString();

// ✅ COMPLIANT (Always outputs UTC in ISO 8601 format ending in 'Z'):
const compliantUtcTime = new Date().toISOString(); // e.g., '2026-11-10T14:15:30.123Z'

const auditLog = {
  eventId: "EVT-10293",
  eventType: "DEALER_PERMISSION_GRANTED",
  timestampUtc: compliantUtcTime,
  actor: "admin@msxi.com"
};
```

---

### 3. C# / .NET (Enterprise Core & Valuation Engine)

```csharp
// ❌ NON-COMPLIANT (Captures server local time):
DateTime badTime = DateTime.Now;

// ✅ COMPLIANT (Uses DateTimeOffset or UtcNow with 'o' round-trip ISO format):
DateTimeOffset utcNow = DateTimeOffset.UtcNow;
string compliantTimestamp = utcNow.ToString("o"); // e.g., '2026-11-10T14:15:30.1234567Z'
```

---

### 4. Database SQL Schemas (Cloud SQL)

When writing database migration scripts or creating tables:

```sql
-- Microsoft SQL Server:
CREATE TABLE dbo.AppraisalAuditLog (
    AuditId BIGINT IDENTITY(1,1) PRIMARY KEY,
    AppraisalId UNIQUEIDENTIFIER NOT NULL,
    ActionType NVARCHAR(50) NOT NULL,
    CreatedAtUtc DATETIME2(7) NOT NULL DEFAULT (SYSUTCDATETIME()) -- ✅ Always SYSUTCDATETIME()
);

-- PostgreSQL:
CREATE TABLE appraisal_audit_log (
    audit_id BIGSERIAL PRIMARY KEY,
    appraisal_id UUID NOT NULL,
    action_type VARCHAR(50) NOT NULL,
    created_at_utc TIMESTAMPTZ NOT NULL DEFAULT (CURRENT_TIMESTAMP AT TIME ZONE 'UTC') -- ✅ Always UTC
);
```
