-- ==============================================================================
-- Appraiso CIS Safeguard 8.4: Database Time Synchronization & UTC Verification
-- Target: Cloud SQL Instances (PostgreSQL & Microsoft SQL Server)
-- Purpose: Verify database engine timezone, clock offset, and UTC compliance
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- SECTION A: For Microsoft SQL Server Instances (Cloud SQL / Self-Managed)
-- ------------------------------------------------------------------------------
-- 1. Check Server Local Time vs UTC Time
SELECT 
    SYSDATETIME() AS Local_Server_Time,
    SYSUTCDATETIME() AS Universal_UTC_Time,
    DATEDIFF(MINUTE, SYSUTCDATETIME(), SYSDATETIME()) AS TimeZone_Offset_Minutes;

-- 2. Verify Appraisal Tables Use UTC Defaults (Audit Compliance Check)
-- All audit & transactional tables must use GETUTCDATE() or SYSUTCDATETIME()
SELECT 
    t.name AS Table_Name,
    c.name AS Column_Name,
    d.definition AS Default_Constraint_Definition
FROM sys.default_constraints d
INNER JOIN sys.columns c ON d.parent_object_id = c.object_id AND d.parent_column_id = c.column_id
INNER JOIN sys.tables t ON t.object_id = d.parent_object_id
WHERE d.definition LIKE '%GETUTCDATE%' 
   OR d.definition LIKE '%SYSUTCDATETIME%'
   OR d.definition LIKE '%GETDATE%';

-- ------------------------------------------------------------------------------
-- SECTION B: For PostgreSQL Instances (Cloud SQL PostgreSQL)
-- ------------------------------------------------------------------------------
-- 1. Check Current Database Timezone (Must return 'UTC')
-- SHOW timezone;

-- 2. Check Database Current UTC Timestamp
-- SELECT 
--     CURRENT_TIMESTAMP AS Current_Database_Time,
--     CURRENT_TIMESTAMP AT TIME ZONE 'UTC' AS Standardized_UTC_Time,
--     EXTRACT(TIMEZONE FROM CURRENT_TIMESTAMP) / 3600 AS TimeZone_Offset_Hours;

-- 3. If timezone is NOT UTC, enforce UTC at the database level:
-- ALTER DATABASE postgres SET timezone TO 'UTC';
-- ALTER DATABASE appraiso_db SET timezone TO 'UTC';
