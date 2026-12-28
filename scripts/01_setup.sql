/* Creates a fictional ERP-style receivables table. All data is generated; no real data.
   Drops and recreates the MaxIndexLab database: run it on a lab instance only. */
SET NOCOUNT ON;
USE master;
IF DB_ID('MaxIndexLab') IS NOT NULL
BEGIN
    ALTER DATABASE MaxIndexLab SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE MaxIndexLab;
END;
CREATE DATABASE MaxIndexLab;
ALTER DATABASE MaxIndexLab SET RECOVERY SIMPLE;
GO
USE MaxIndexLab;
GO
CREATE TABLE dbo.receivables (
    id            int IDENTITY(1,1) NOT NULL,
    branch        char(6)       NOT NULL,
    customer_id   int           NOT NULL,
    due_date      date          NOT NULL,
    amount        decimal(12,2) NOT NULL,
    settlement_no int           NOT NULL,   -- 0 = not settled yet
    notes         char(250)     NOT NULL,   -- makes the row wide, as in an ERP table
    CONSTRAINT pk_receivables PRIMARY KEY CLUSTERED (id)
);
GO
INSERT INTO dbo.receivables WITH (TABLOCK)
       (branch, customer_id, due_date, amount, settlement_no, notes)
SELECT RIGHT('000000' + CAST(n % 40 + 1 AS varchar(6)), 6),
       n % 50000 + 1,
       DATEADD(DAY, n % 1500, '2023-01-01'),
       CAST(n % 90000 AS decimal(12,2)) / 10 + 5,
       CASE WHEN n % 5 = 0 THEN 0 ELSE n / 3 END,
       'fictional row'
FROM (SELECT TOP (1500000) CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS int) AS n
      FROM sys.all_columns AS a CROSS JOIN sys.all_columns AS b) AS t;

-- An existing index that does NOT help the MAX: settlement_no is not in it.
CREATE INDEX ix_receivables_branch ON dbo.receivables (branch, due_date);
UPDATE STATISTICS dbo.receivables WITH FULLSCAN;
GO
SELECT COUNT(*) AS total_rows, MAX(settlement_no) AS max_settlement FROM dbo.receivables;
