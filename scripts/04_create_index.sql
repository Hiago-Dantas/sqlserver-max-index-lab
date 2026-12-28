/* The fix: the MAX column is the key, the filter column is included.
   The engine starts at the highest value and stops at the first row that passes the filter.
   In production: check edition support for ONLINE = ON, or use a maintenance window. */
SET NOCOUNT ON;
USE MaxIndexLab;
GO
CREATE INDEX ix_receivables_settlement
    ON dbo.receivables (settlement_no DESC) INCLUDE (branch);
