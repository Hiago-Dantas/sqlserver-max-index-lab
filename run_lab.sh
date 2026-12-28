#!/usr/bin/env bash
# Runs the whole lab in a disposable SQL Server 2022 container.
set -euo pipefail
cd "$(dirname "$0")"
NAME=max-index-lab
RUNS="${RUNS:-20}"
export MSSQL_SA_PASSWORD="Lab_$(openssl rand -hex 12)1"   # random, dies with the container

cleanup() { docker rm -f "$NAME" >/dev/null 2>&1 || true; }
trap cleanup EXIT
docker run -d --name "$NAME" --platform linux/amd64 -e ACCEPT_EULA=Y -e MSSQL_SA_PASSWORD \
  -e MSSQL_MEMORY_LIMIT_MB=2048 -v "$PWD/scripts:/scripts:ro" \
  mcr.microsoft.com/mssql/server:2022-latest >/dev/null

sql() { docker exec "$NAME" sh -c '/opt/mssql-tools18/bin/sqlcmd -C -b -S localhost -U sa -P "$MSSQL_SA_PASSWORD" -W "$@"' _ "$@"; }
step() { printf '\n=== %s\n' "$1"; }
workload() { sql -d MaxIndexLab -o /dev/null -Q "SET NOCOUNT ON; DECLARE @i int = 0, @m int; WHILE @i < $RUNS BEGIN SELECT @m = MAX(settlement_no) FROM dbo.receivables WHERE branch > ''; SET @i += 1; END"; }

echo "Waiting for SQL Server..."
ready=0
for _ in $(seq 60); do
  if sql -Q "SELECT 1" >/dev/null 2>&1; then ready=1; break; fi
  sleep 2
done
[ "$ready" = 1 ] || { echo "SQL Server did not start"; docker logs --tail 20 "$NAME"; exit 1; }

step "Setup: 1.5 million fictional rows";    sql -i /scripts/01_setup.sql
sql -Q "ALTER DATABASE SCOPED CONFIGURATION CLEAR PROCEDURE_CACHE; CHECKPOINT; DBCC DROPCLEANBUFFERS WITH NO_INFOMSGS;" -d MaxIndexLab
step "BEFORE: one run";                      sql -i /scripts/02_query.sql
step "BEFORE: $RUNS runs, plan cache";       workload; sql -i /scripts/03_top_queries.sql
step "BEFORE: memory cache";                 sql -i /scripts/05_buffer_pool.sql
step "Creating the index";                   sql -i /scripts/04_create_index.sql
sql -Q "ALTER DATABASE SCOPED CONFIGURATION CLEAR PROCEDURE_CACHE; CHECKPOINT; DBCC DROPCLEANBUFFERS WITH NO_INFOMSGS;" -d MaxIndexLab
step "AFTER: one run";                       sql -i /scripts/02_query.sql
step "AFTER: $RUNS runs, plan cache";        workload; sql -i /scripts/03_top_queries.sql
step "AFTER: memory cache";                  sql -i /scripts/05_buffer_pool.sql
step "Limits of this index";                 sql -i /scripts/06_when_it_does_not_help.sql
