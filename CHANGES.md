# Changes in this revision

- `ractest.sql` held shell commands, not SQL, with RAC syntax that does not run
  (`srvctl status racdb`). Replaced it with `rac_srvctl_examples.sh`, using 12c and later
  `srvctl ... database -db` syntax.
- `killses.sh` matched every username that started with the input (`APP` also killed `APPADMIN`).
  It now matches the exact username by default, with `--prefix` as an explicit option. It works
  across RAC instances (`gv$session`, `@inst_id`), lists sessions before asking, requires typing
  `yes`, validates the username, refuses SYS and SYSTEM, and keeps its kill file in a private
  temporary folder that is removed on exit.
- `tbsreclaim.sql` now credits Tom Kyte's "maxshrink" script, which it is adapted from.
- Replaced the one-line `readME.md` with a `README.md` that describes each script.
