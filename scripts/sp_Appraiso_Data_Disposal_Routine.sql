-- ==============================================================================
-- APPRAISO CLOUD SQL: APPLICATION AUDIT & DATA DISPOSAL PROCEDURES
-- Standards: CIS Controls v8.1 Safeguards 3.3, 3.4 & MSXI Classification Register
-- Engine: Microsoft SQL Server 2019 Standard
-- ==============================================================================

USE [appraiso_db];
GO

-- ==============================================================================
-- 1. CENTRAL IMMUTABLE APPLICATION AUDIT EVENTS TABLE (CIS 3.3)
-- Captures: Read, Change, Delete, Signed URL Issuance, AI Generation, Human Override.
-- Rule: NEVER log plaintext secrets, passwords, or full binary evidence payloads.
-- ==============================================================================
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[AppraisoAuditEvents]') AND type in (N'U'))
BEGIN
    CREATE TABLE [dbo].[AppraisoAuditEvents] (
        [AuditEventId]        BIGINT IDENTITY(1,1) NOT NULL,
        [EventTimestamp]      DATETIMEOFFSET(7) NOT NULL DEFAULT (SYSDATETIMEOFFSET()),
        [UserId]              NVARCHAR(100) NOT NULL,
        [UserRole]            NVARCHAR(50) NOT NULL,
        [DealerId]            NVARCHAR(50) NULL,
        [EventType]           NVARCHAR(50) NOT NULL, 
        -- EventType Enum: SENSITIVE_READ, SENSITIVE_CHANGE, SENSITIVE_DELETE, 
        --                 SIGNED_URL_ISSUED, AUDIT_RESULT_CHANGED, 
        --                 AI_SUGGESTION_GENERATED, HUMAN_OVERRIDE, REPORT_GENERATED
        [ResourceTarget]      NVARCHAR(100) NOT NULL, -- e.g. 'dbo.AppraisalJobs', 'gs://appraiso-evidence'
        [ResourceId]          NVARCHAR(100) NOT NULL, -- e.g. AppraisalId, VIN
        [ClientIpAddress]     NVARCHAR(45) NOT NULL,
        [EventDetailsSummary] NVARCHAR(1000) NOT NULL, -- Sanitized summary (NO secrets/PII payloads)
        [IsImmutable]         BIT NOT NULL DEFAULT (1),
        CONSTRAINT [PK_AppraisoAuditEvents] PRIMARY KEY CLUSTERED ([AuditEventId] ASC)
    );

    CREATE NONCLUSTERED INDEX [IX_AppraisoAuditEvents_Timestamp] 
        ON [dbo].[AppraisoAuditEvents] ([EventTimestamp] DESC);
    CREATE NONCLUSTERED INDEX [IX_AppraisoAuditEvents_Dealer_User] 
        ON [dbo].[AppraisoAuditEvents] ([DealerId], [UserId]);
END;
GO

-- Prevent any UPDATE or DELETE operations on the Audit Events Table (Enforce Immutability)
IF NOT EXISTS (SELECT * FROM sys.triggers WHERE name = 'TR_AppraisoAuditEvents_PreventTampering')
BEGIN
    EXEC('
    CREATE TRIGGER [dbo].[TR_AppraisoAuditEvents_PreventTampering]
    ON [dbo].[AppraisoAuditEvents]
    INSTEAD OF UPDATE, DELETE
    AS
    BEGIN
        RAISERROR (''Security Violation: AppraisoAuditEvents is an immutable audit log. Records cannot be updated or deleted.'', 16, 1);
        ROLLBACK TRANSACTION;
    END;
    ');
END;
GO

-- ==============================================================================
-- 2. AUTOMATED DATA DISPOSAL STORED PROCEDURE (CIS 3.4)
-- Scope:
--  - DC-04 (Appraisals): Hard purge records older than 6 years (2190 days)
--  - DC-02 (User PII)  : Anonymize offboarded dealer users > 6 years post-termination
--  - DC-12/01 (URLs)   : Cascade delete metadata pointers matching GCS bucket lifecycle
-- ==============================================================================
CREATE OR ALTER PROCEDURE [dbo].[sp_Appraiso_Data_Disposal_Routine]
    @RetentionDaysAppraisals INT = 2190, -- 6 Years
    @RetentionDaysUserLogs  INT = 2190, -- 6 Years
    @DryRun                 BIT = 0     -- Set to 1 to preview count without deleting
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @CutoffDateAppraisals DATETIME = DATEADD(DAY, -@RetentionDaysAppraisals, GETUTCDATE());
    DECLARE @CutoffDateUsers      DATETIME = DATEADD(DAY, -@RetentionDaysUserLogs, GETUTCDATE());
    DECLARE @PurgedAppraisalsCount INT = 0;
    DECLARE @AnonymizedUsersCount INT = 0;

    PRINT '================================================================';
    PRINT ' Starting Appraiso Automated Data Disposal Routine (CIS 3.4)';
    PRINT ' Appraisal Cutoff Date: ' + CONVERT(VARCHAR(30), @CutoffDateAppraisals, 120);
    PRINT ' User Anonymize Cutoff: ' + CONVERT(VARCHAR(30), @CutoffDateUsers, 120);
    PRINT ' Dry Run Mode: ' + CASE WHEN @DryRun = 1 THEN 'TRUE (Preview Only)' ELSE 'FALSE (Active Purge)' END;
    PRINT '================================================================';

    -- --------------------------------------------------------------------------
    -- STEP 1: Purge Completed Appraisal Workflows (DC-04) > 6 Years
    -- --------------------------------------------------------------------------
    IF @DryRun = 1
    BEGIN
        SELECT @PurgedAppraisalsCount = COUNT(*)
        FROM [dbo].[AppraisalJobs]
        WHERE [TransactionStatus] = 'COMPLETED'
          AND [CompletionTimestamp] < @CutoffDateAppraisals;

        PRINT '[PREVIEW] Appraisal records eligible for permanent purge: ' + CAST(@PurgedAppraisalsCount AS VARCHAR(10));
    END
    ELSE
    BEGIN
        BEGIN TRANSACTION;

        -- 1a. Delete dependent AI Analysis Details (DC-07)
        DELETE A
        FROM [dbo].[AIAnalysisDetails] A
        INNER JOIN [dbo].[AppraisalJobs] J ON A.AuditId = J.AppraisalId
        WHERE J.TransactionStatus = 'COMPLETED'
          AND J.CompletionTimestamp < @CutoffDateAppraisals;

        -- 1b. Delete dependent Evidence Metadata URLs (DC-01)
        DELETE E
        FROM [dbo].[BucketEvidenceURLs] E
        INNER JOIN [dbo].[AppraisalJobs] J ON E.AuditId = J.AppraisalId
        WHERE J.TransactionStatus = 'COMPLETED'
          AND J.CompletionTimestamp < @CutoffDateAppraisals;

        -- 1c. Delete primary Appraisal Jobs (DC-04)
        DELETE FROM [dbo].[AppraisalJobs]
        WHERE [TransactionStatus] = 'COMPLETED'
          AND [CompletionTimestamp] < @CutoffDateAppraisals;

        SET @PurgedAppraisalsCount = @@ROWCOUNT;

        -- Log Central Disposal Event
        INSERT INTO [dbo].[AppraisoAuditEvents] (
            [UserId], [UserRole], [EventType], [ResourceTarget], [ResourceId], [ClientIpAddress], [EventDetailsSummary]
        ) VALUES (
            'SYSTEM_DISPOSAL_AGENT', 'AUTOMATED_CRON', 'SENSITIVE_DELETE', 'dbo.AppraisalJobs', 'BULK_PURGE', '127.0.0.1',
            'Automated disposal routine permanently purged ' + CAST(@PurgedAppraisalsCount AS VARCHAR(10)) + ' completed appraisals older than 6 years.'
        );

        COMMIT TRANSACTION;
        PRINT '[SUCCESS] Permanently purged ' + CAST(@PurgedAppraisalsCount AS VARCHAR(10)) + ' expired appraisal records.';
    END;

    -- --------------------------------------------------------------------------
    -- STEP 2: Anonymize Offboarded Dealer Users (DC-02) > 6 Years Post-Termination
    -- Replaces PII with cryptographic hashes / pseudonyms (GDPR Art. 17 compliance)
    -- --------------------------------------------------------------------------
    IF @DryRun = 1
    BEGIN
        SELECT @AnonymizedUsersCount = COUNT(*)
        FROM [dbo].[DealerUsers]
        WHERE [AccountStatus] = 'TERMINATED'
          AND [TerminationDate] < @CutoffDateUsers
          AND [IsAnonymized] = 0;

        PRINT '[PREVIEW] User accounts eligible for PII anonymization: ' + CAST(@AnonymizedUsersCount AS VARCHAR(10));
    END
    ELSE
    BEGIN
        BEGIN TRANSACTION;

        UPDATE [dbo].[DealerUsers]
        SET [FullName]      = 'ANONYMIZED_USER_' + CAST([UserId] AS VARCHAR(20)),
            [Email]         = 'anonymized_' + HASHBYTES('SHA2_256', CAST([UserId] AS VARCHAR(20))) + '@redacted.appraiso.internal',
            [PhoneNumber]   = NULL,
            [LastLoginIP]   = '0.0.0.0',
            [PasswordHash]  = 'REDACTED_PURGED',
            [IsAnonymized]  = 1,
            [AnonymizedDate]= GETUTCDATE()
        WHERE [AccountStatus] = 'TERMINATED'
          AND [TerminationDate] < @CutoffDateUsers
          AND [IsAnonymized] = 0;

        SET @AnonymizedUsersCount = @@ROWCOUNT;

        -- Log Central Disposal Event
        INSERT INTO [dbo].[AppraisoAuditEvents] (
            [UserId], [UserRole], [EventType], [ResourceTarget], [ResourceId], [ClientIpAddress], [EventDetailsSummary]
        ) VALUES (
            'SYSTEM_DISPOSAL_AGENT', 'AUTOMATED_CRON', 'SENSITIVE_CHANGE', 'dbo.DealerUsers', 'BULK_ANONYMIZE', '127.0.0.1',
            'GDPR Article 17 automated disposal routine anonymized PII for ' + CAST(@AnonymizedUsersCount AS VARCHAR(10)) + ' terminated dealer accounts.'
        );

        COMMIT TRANSACTION;
        PRINT '[SUCCESS] Anonymized ' + CAST(@AnonymizedUsersCount AS VARCHAR(10)) + ' expired user accounts.';
    END;

    PRINT '================================================================';
    PRINT ' Appraiso Automated Data Disposal Routine Completed Successfully';
    PRINT '================================================================';
END;
GO
