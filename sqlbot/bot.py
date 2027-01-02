#!/usr/bin/env python3
import json
import os
import socket
import sys
import time
import unicodedata
import urllib.parse
import urllib.request
from pathlib import Path

sys.path.insert(0, "/opt/telegram-bot/vendor")
import pytds

TOKEN_PATH = Path("/root/.telegram-bot-token")
DB_PASSWORD_PATH = Path("/root/.mssql-sa-password")
OWNER_CHAT_ID_PATH = Path("/root/.telegram-bot-owner-id")
DB_SERVER = "127.0.0.1"
DB_PORT = 1433
DB_NAME = "BotScratch"
SQL_TIMEOUT_SECONDS = 5
ROW_LIMIT = 20
CELL_LIMIT = 240
MESSAGE_LIMIT = 3800
API_BASE = "https://api.telegram.org/bot{token}/{method}"


def read_root_secret(path):
    info = path.stat()
    if info.st_uid != 0 or (info.st_mode & 0o777) != 0o600:
        raise RuntimeError("credential file must be root-owned with mode 600")
    value = path.read_text(encoding="utf-8").strip()
    if not value:
        raise RuntimeError("credential file is empty")
    return value


def api_call(token, method, params=None, timeout=40):
    params = params or {}
    url = API_BASE.format(token=token, method=method)
    if method in {"getUpdates", "getMe"}:
        url += "?" + urllib.parse.urlencode(params)
        request = urllib.request.Request(url, method="GET")
    else:
        data = json.dumps(params, ensure_ascii=False).encode("utf-8")
        request = urllib.request.Request(
            url,
            data=data,
            headers={"Content-Type": "application/json"},
            method="POST",
        )
    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:
            payload = json.loads(response.read().decode("utf-8"))
    except Exception:
        # HTTP exceptions can contain the tokenized URL. Never log them.
        raise RuntimeError("Telegram API request failed") from None
    if not payload.get("ok"):
        raise RuntimeError("Telegram API returned an unsuccessful result")
    return payload.get("result")


def send_message(token, chat_id, text):
    api_call(token, "sendMessage", {"chat_id": chat_id, "text": text[:MESSAGE_LIMIT]}, timeout=20)


def clean_cell(value):
    if value is None:
        text = "NULL"
    elif isinstance(value, bytes):
        text = value.hex()
    else:
        text = str(value)
    text = text.replace("\r", "\\r").replace("\n", "\\n").replace("\t", "\\t")
    text = "".join(ch if unicodedata.category(ch) not in {"Cc", "Cf"} else "?" for ch in text)
    if len(text) > CELL_LIMIT:
        text = text[: CELL_LIMIT - 3] + "..."
    return text


def format_sql_result(cursor, rows):
    if cursor.description is None:
        affected = cursor.rowcount
        if affected is None or affected < 0:
            return "Statement completed."
        return f"Statement completed. Rows affected: {affected}."

    column_names = [str(column[0]) for column in cursor.description]
    visible_columns = column_names[:8]
    lines = [" | ".join(clean_cell(name) for name in visible_columns)]
    for row in rows[:ROW_LIMIT]:
        lines.append(" | ".join(clean_cell(value) for value in row[:8]))
    notes = []
    if len(column_names) > 8:
        notes.append("extra columns omitted")
    if len(rows) > ROW_LIMIT:
        notes.append(f"row cap: {ROW_LIMIT}")
    if notes:
        lines.append("(" + "; ".join(notes) + ")")
    result = "\n".join(lines)
    if len(result) > MESSAGE_LIMIT:
        result = result[: MESSAGE_LIMIT - 24] + "\n[output truncated]"
    return result


def run_sql(query, db_password, bot_token):
    try:
        with pytds.connect(
            server=DB_SERVER,
            port=DB_PORT,
            user="sa",
            password=db_password,
            database=DB_NAME,
            timeout=SQL_TIMEOUT_SECONDS,
            login_timeout=SQL_TIMEOUT_SECONDS,
            autocommit=True,
        ) as connection:
            with connection.cursor() as cursor:
                cursor.execute(query)
                if cursor.description is None:
                    rows = []
                else:
                    rows = cursor.fetchmany(ROW_LIMIT + 1)
                return format_sql_result(cursor, rows)
    except (TimeoutError, socket.timeout):
        return f"SQL timed out after {SQL_TIMEOUT_SECONDS} seconds."
    except Exception as exc:
        error = str(exc) or type(exc).__name__
        for secret in (bot_token, db_password):
            if secret:
                error = error.replace(secret, "[redacted]")
        error = " ".join(error.split())
        return "SQL error: " + error[:1200]


def handle_update(update, token, db_password, owner_chat_id):
    message = update.get("message") or update.get("edited_message")
    if not message or not isinstance(message.get("text"), str):
        return
    chat = message.get("chat") or {}
    chat_id = chat.get("id")
    if chat_id is None:
        return
    text = message["text"]
    command_token = text.strip().split(maxsplit=1)[0] if text.strip() else ""
    command = command_token.split("@", 1)[0].lower()

    if command == "/id":
        send_message(token, chat_id, str(chat_id))
        return
    if command == "/start":
        send_message(token, chat_id, "البوت جاهز. ابعت استعلام SQL؛ /id يعرض رقم المحادثة.")
        return
    if command.startswith("/"):
        send_message(token, chat_id, "أرسل استعلام SQL أو استخدم /id لمعرفة رقم المحادثة.")
        return
    if int(chat_id) != owner_chat_id:
        send_message(token, chat_id, f"غير مصرح باستعلامات SQL. رقم محادثتك: {chat_id}")
        return
    if not text.strip():
        send_message(token, chat_id, "أرسل استعلام SQL.")
        return

    result = run_sql(text, db_password, token)
    send_message(token, chat_id, result)


def poll(token, db_password, owner_chat_id):
    offset = None
    backoff = 2
    first_request = True
    print("Polling started", flush=True)
    while True:
        try:
            params = {"timeout": 1 if first_request else 30}
            if offset is not None:
                params["offset"] = offset
            updates = api_call(token, "getUpdates", params, timeout=40)
            first_request = False
            if not isinstance(updates, list):
                raise RuntimeError("Unexpected updates result")
            print("Polling response received", flush=True)
            backoff = 2
            for update in updates:
                update_id = update.get("update_id")
                if isinstance(update_id, int):
                    offset = max(offset or 0, update_id + 1)
                try:
                    handle_update(update, token, db_password, owner_chat_id)
                except Exception:
                    # Keep message contents and credentials out of the journal.
                    print("Update handling failed", file=sys.stderr, flush=True)
        except Exception:
            print("Telegram API request failed; retrying", file=sys.stderr, flush=True)
            time.sleep(backoff)
            backoff = min(backoff * 2, 60)


def main():
    try:
        token = read_root_secret(TOKEN_PATH)
        db_password = read_root_secret(DB_PASSWORD_PATH)
        owner_chat_id = int(read_root_secret(OWNER_CHAT_ID_PATH))
    except Exception:
        print("Required root-only configuration is unavailable", file=sys.stderr)
        return 2
    poll(token, db_password, owner_chat_id)


if __name__ == "__main__":
    raise SystemExit(main())
