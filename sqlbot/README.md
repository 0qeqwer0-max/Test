# SQL Server Telegram test bot

A disposable setup for the Railway trial VM. One Python script installs the SQL Server 2019 rootfs under `/tmp/u20`, configures SQL to listen on loopback, creates a fresh `BotScratch` database, and starts the Telegram SQL poller. The installer embeds the tested `bot.py` and `python-tds` dependency, so it does not need pip or a preinstalled Python package.

## Install

Run as root on the VM. Beforehand, provide the BotFather token through a root-only file or the `TELEGRAM_BOT_TOKEN` environment variable. The script stores the token at mode 600 outside the SQL chroot. It generates the SA password and stores it in `/root/.mssql-sa-password`, also mode 600. Do not pass the token on the command line.

```sh
export TELEGRAM_BOT_TOKEN_FILE=/root/.telegram-bot-token
export OWNER_CHAT_ID='<your private Telegram chat ID>'
python3 setup_sql_telegram.py \
  'https://github.com/HazemAhmed01/mssql-2019-cloud/releases/download/v2.0/mssql_u20_golden.tar.gz' \
  "$OWNER_CHAT_ID"
```

The owner chat ID is a runtime input, not stored in this repository. The script prints the bot handle, running process IDs, listener, database, self-test result, phase times, and total elapsed time. It checks the token with Telegram, waits for a real SQL query to succeed, starts the poller, waits for a successful `getUpdates`, and runs a SQL query through the same bot handler path with Telegram sending stubbed.

The first run caches the rootfs tarball at `/root/.cache/mssql_u20_golden.tar.gz`. Later runs reuse a matching archive found under `/root` or `/tmp`; set `MSSQL_ARCHIVE_PATH` to choose a different local archive path. The script skips digest and archive-path validation by design. Each run replaces `/tmp/u20` and its database contents, then recreates `BotScratch`.

## Bot behavior and limits

- SQL runs as `sa` against `BotScratch` at `127.0.0.1:1433`.
- Only the owner chat ID supplied at install can execute SQL. `/id` works for any chat and returns that chat's ID; other chats get a brief refusal.
- Queries time out after 5 seconds. Responses show up to 20 rows, 8 columns, and 240 characters per cell, with a 3,800-character message cap. SQL errors are returned as text.
- The Telegram token and generated SA password are kept in root-only files outside the chroot and are not included in these files.

## Measured setup time

Measured on the Railway VM during one successful run after clearing the tarball cache. The asset was about 697 MB. These times are from script invocation to its successful self-test, not from provisioning a new VM. Network time can vary.

| Phase | Time |
| --- | ---: |
| Download/archive lookup | 5.8 s, downloaded |
| Stop and cleanup | 0.3 s |
| Extract and configure | 22.5 s |
| SQL start to first successful query | 11.5 s |
| Bot start, Telegram check and first poll response | 0.6 s |
| Bot-handler SQL self-test | 0.0 s |
| Total | 40.7 s |

A follow-up began after `/tmp/u20` and `/opt/telegram-bot` had been removed, with the cached archive available. It completed in 41.9 s: archive lookup 0.0 s, cleanup 0.0 s, extract/configure 24.4 s, SQL start 14.4 s, bot start 3.1 s, and handler self-test 0.1 s. That run verifies the installer restores the bot and vendored driver without relying on a preexisting bot directory or Python package.

## Two things to keep in mind

The bundled `LD_PRELOAD` memory shim can make the SQL log say `Detected 2000 MB`. That is a fake reading; the VM's measured cgroup limit was about 1.86 GiB. Trust the VM limit, not that log line.

Railway says a free trial VM has a 60-minute build window, then 24 hours to claim it. An unclaimed VM and its files are deleted. Source: https://railway.com/free-vm
