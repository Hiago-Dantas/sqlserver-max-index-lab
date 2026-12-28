/* How to find it: order the plan cache by TOTAL reads, not only by duration.
   total_logical_reads is accumulated since the plan was cached. For one run, use the average. */
SET NOCOUNT ON;
USE MaxIndexLab;
GO
SELECT TOP (10)
       qs.execution_count                                                AS executions,
       qs.total_logical_reads / qs.execution_count                       AS avg_reads,
       CAST(qs.total_logical_reads * 8 / 1024.0 / 1024 AS decimal(18,2)) AS total_read_gb,
       qs.total_elapsed_time / 1000 / qs.execution_count                 AS avg_ms,
       LEFT(LTRIM(SUBSTRING(st.text, qs.statement_start_offset / 2 + 1,
            (CASE qs.statement_end_offset WHEN -1 THEN DATALENGTH(st.text)
                  ELSE qs.statement_end_offset END - qs.statement_start_offset) / 2 + 1)), 90) AS statement_text
FROM sys.dm_exec_query_stats AS qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) AS st
WHERE st.text LIKE '%settlement_no%'
  AND st.text NOT LIKE '%dm_exec_query_stats%'
ORDER BY qs.total_logical_reads DESC;
