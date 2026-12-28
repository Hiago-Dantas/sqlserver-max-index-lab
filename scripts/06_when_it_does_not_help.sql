/* Two checks on the limits of this index:
   A) same key in ASCENDING order: SQL Server can read an index backwards, so it works too;
   B) a filter that matches no row: there is nothing to stop at, so the whole index is read. */
SET NOCOUNT ON;
USE MaxIndexLab;
GO
CREATE INDEX ix_test_asc ON dbo.receivables (settlement_no) INCLUDE (branch);
GO
SET STATISTICS IO ON;
PRINT 'A) ascending index';
SELECT MAX(settlement_no) AS max_settlement
FROM dbo.receivables WITH (INDEX (ix_test_asc)) WHERE branch > '';
PRINT 'B) filter that matches no row';
SELECT MAX(settlement_no) AS max_settlement
FROM dbo.receivables WITH (INDEX (ix_receivables_settlement)) WHERE branch > '999999';
SET STATISTICS IO OFF;
GO
DROP INDEX ix_test_asc ON dbo.receivables;
