# TECH_VERIFY: running SQL Server to check the T-SQL video

This records what a verifier ran once, to check the facts in `examples/tsql_review.st`.
It is not a tested install script. It was not repeated and nothing here is automated.
The raw output is in `examples/tsql/verification_log.txt` (SQL Server 2019 15.0.4385.2).

## Source
The user's prepared tarball (697 MB download, about 1.8 GB extracted under /tmp/u20):
https://github.com/HazemAhmed01/mssql-2019-cloud/releases/download/v2.0/mssql_u20_golden.tar.gz

The user's original commands: `sudo tar`, `sudo mount --bind` of /proc, /sys and /dev, then
`sudo chroot /tmp/u20 su -s /bin/bash mssql -c "LD_PRELOAD=/opt/mssql/lib/libfake_mem.so ACCEPT_EULA=Y MSSQL_PID=Developer /opt/mssql/bin/sqlservr"`.

## What differed in the sandbox
- sudo needed a password, and mknod was blocked, so extracting the /dev nodes failed.
- `su` to the mssql user cannot work in an unprivileged single-uid namespace.

## The equivalent that worked
1. `unshare -r -m` (fake root, private mount namespace).
2. `mount --rbind` of /proc, /sys and /dev into /tmp/u20.
3. `chroot /tmp/u20`, then run `/opt/mssql/bin/sqlservr` with `LD_PRELOAD=libfake_mem.so`, `ACCEPT_EULA=Y`, `MSSQL_PID=Developer`. It ran as fake root without complaint.

## Fixes the image needed
- No /etc/hosts. SQL Server must resolve its own name, so add `127.0.0.1 localhost` plus the hostname.
- master.mdf had an unknown pre-set SA password. It was reset with `sqlservr --reset-sa-password` and a throwaway `MSSQL_SA_PASSWORD`. No credentials are kept in this repo.
- No sqlcmd or ODBC driver. The verifier used python pymssql over TDS on 127.0.0.1:1433.

## Resources observed
mssql.conf `memorylimitmb=640`; RSS 653 MB; 116 threads; on a 2 GB box. Startup to ready about 6 s. Statements took milliseconds.

## Batch note
Send CREATE DATABASE and USE as separate batches (GO between them in SSMS). In one batch you get error 911.

## Limits
- Run once, by one verifier. The steps above are as reported, not re-run by the repo maintainer.
- The Pharo side never ran SQL Server. The video quotes the log.
- Other SQL Server versions, compat levels (except the 8152 note in the log) and Windows were not tested.
- The tarball is third-party and was not inspected by the maintainer.
