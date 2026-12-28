/* Who is using the memory cache (buffer pool)? One row per index.
   Can be slow on servers with a lot of memory: run it off-peak. */
SET NOCOUNT ON;
USE MaxIndexLab;
GO
SELECT i.name                                          AS index_name,
       COUNT(*)                                        AS cached_pages,
       CAST(COUNT(*) * 8 / 1024.0 AS decimal(18,1))    AS cached_mb
FROM sys.dm_os_buffer_descriptors AS bd
JOIN sys.allocation_units AS au ON au.allocation_unit_id = bd.allocation_unit_id
JOIN sys.partitions AS p ON p.hobt_id = au.container_id AND au.type IN (1, 3)
JOIN sys.indexes AS i ON i.object_id = p.object_id AND i.index_id = p.index_id
WHERE bd.database_id = DB_ID() AND p.object_id = OBJECT_ID('dbo.receivables')
GROUP BY i.name
ORDER BY cached_pages DESC;
