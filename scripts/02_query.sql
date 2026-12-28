/* The "harmless" query: get the highest settlement number.
   Run it before and after 04_create_index.sql and compare "logical reads". */
SET NOCOUNT ON;
USE MaxIndexLab;
GO
SET STATISTICS IO, TIME ON;
SELECT MAX(settlement_no) AS max_settlement
FROM dbo.receivables
WHERE branch > '';
SET STATISTICS IO, TIME OFF;
