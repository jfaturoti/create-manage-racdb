#!/usr/bin/env bash
# Kill the sessions of one database user, across all RAC instances.
#
# Usage:
#   ./killses.sh ORACLE_SID USERNAME            exact username match (default)
#   ./killses.sh ORACLE_SID USERNAME --prefix   every username that starts with USERNAME
#
# It lists the sessions first and asks before killing anything.
set -euo pipefail
umask 077

if [ $# -lt 2 ] || [ $# -gt 3 ]; then
  echo "usage: $0 ORACLE_SID USERNAME [--prefix]" >&2
  exit 1
fi

export ORACLE_SID=$1
USERNAME=$(echo "$2" | tr '[:lower:]' '[:upper:]')
MODE=${3:-}

# Plain Oracle identifiers only, so the name cannot inject SQL.
if ! [[ "$USERNAME" =~ ^[A-Z][A-Z0-9_\$#]{0,127}$ ]]; then
  echo "invalid username: $USERNAME" >&2
  exit 1
fi
case "$USERNAME" in
  SYS|SYSTEM)
    echo "refusing to kill sessions for $USERNAME" >&2
    exit 1 ;;
esac

if [ "$MODE" = "--prefix" ]; then
  MATCH="username LIKE '${USERNAME}%'"
elif [ -z "$MODE" ]; then
  MATCH="username = '${USERNAME}'"
else
  echo "unknown option: $MODE" >&2
  exit 1
fi

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
KILL_SQL="$WORK/kill.sql"

echo "Sessions matching: $MATCH"
sqlplus -S -L / as sysdba <<EOF
WHENEVER SQLERROR EXIT FAILURE
SET PAGESIZE 100 LINESIZE 200 FEEDBACK ON
COLUMN username FORMAT a20
COLUMN machine FORMAT a30
COLUMN program FORMAT a30
SELECT inst_id, sid, serial#, username, status, machine, program
FROM gv\$session
WHERE type = 'USER' AND $MATCH
ORDER BY inst_id, sid;
EXIT
EOF

sqlplus -S -L / as sysdba > "$KILL_SQL" <<EOF
WHENEVER SQLERROR EXIT FAILURE
SET HEADING OFF FEEDBACK OFF PAGESIZE 0 LINESIZE 200 TRIMSPOOL ON
SELECT 'ALTER SYSTEM KILL SESSION ''' || sid || ',' || serial# || ',@' || inst_id || ''' IMMEDIATE;'
FROM gv\$session
WHERE type = 'USER' AND $MATCH;
EXIT
EOF

COUNT=$(grep -c "KILL SESSION" "$KILL_SQL" || true)
if [ "$COUNT" -eq 0 ]; then
  echo "No sessions to kill."
  exit 0
fi

read -r -p "Kill these $COUNT session(s) on $ORACLE_SID? Type yes to continue: " answer
if [ "$answer" != "yes" ]; then
  echo "Not killed. Nothing was changed."
  exit 0
fi

echo "EXIT" >> "$KILL_SQL"
sqlplus -S -L / as sysdba @"$KILL_SQL"
echo "Kill commands sent for $COUNT session(s)."
