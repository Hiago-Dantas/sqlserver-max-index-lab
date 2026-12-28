/* Removes only the index created in 04. */
USE MaxIndexLab;
GO
DROP INDEX IF EXISTS ix_receivables_settlement ON dbo.receivables;
