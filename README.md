# create-manage-racdb

Day-to-day DBA scripts for Oracle Database and RAC.

| File | What it does |
|---|---|
| `rac_srvctl_examples.sh` | Reference `srvctl` commands: status, config, start and stop the database, instances and services |
| `killses.sh` | Lists, then kills, one user's sessions across all RAC instances after a typed confirmation. Exact username match by default; `--prefix` matches every username that starts with the name |
| `tbsreclaim.sql` | Reports how far each datafile can shrink and generates the RESIZE commands (adapted from Tom Kyte's "maxshrink") |
| `retrieve-bind-variables.sql` | Shows the captured bind values for a SQL_ID |

Run the shell scripts as the Oracle software owner, with `sqlplus` on the `PATH`.
