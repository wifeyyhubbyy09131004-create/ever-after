#!/usr/bin/env python3
"""Static checks for the Ever After web/PWA shell."""
from html.parser import HTMLParser
from pathlib import Path
import json
import re
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
html = (root / "index.html").read_text(encoding="utf-8")
sw = root / "service-worker.js"
manifest = root / "manifest.webmanifest"
migration = root / "supabase/migrations/202612260001_notifications.sql"

class IdParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = []
    def handle_starttag(self, tag, attrs):
        for key, value in attrs:
            if key == "id" and value:
                self.ids.append(value)

parser = IdParser()
parser.feed(html)
duplicates = sorted({value for value in parser.ids if parser.ids.count(value) > 1})
if duplicates:
    raise SystemExit(f"Duplicate HTML IDs: {duplicates}")

id_set = set(parser.ids)
references = set(re.findall(r'\\$\\(\\s*["\']([^"\']+)["\']\\s*\\)', html))
missing = sorted(references - id_set)
if missing:
    raise SystemExit(f"JavaScript references missing HTML IDs: {missing}")

inline_scripts = re.findall(r"<script>(.*?)</script>", html, flags=re.S)
if len(inline_scripts) != 1:
    raise SystemExit(f"Expected one inline app script, found {len(inline_scripts)}")
with tempfile.NamedTemporaryFile("w", suffix=".js", encoding="utf-8") as handle:
    handle.write(inline_scripts[0])
    handle.flush()
    subprocess.run(["node", "--check", handle.name], check=True)

subprocess.run(["node", "--check", str(sw)], check=True)
json.loads(manifest.read_text(encoding="utf-8"))

sql = migration.read_text(encoding="utf-8")
if "end;\\n$$;\\n\\nrevoke all on function public.notify_partner_login()" not in sql:
    raise SystemExit("Notification RPC closing delimiter is missing or malformed")
if "end;\\n$;\\n\\nrevoke all on function public.notify_partner_login()" in sql:
    raise SystemExit("Found malformed notification RPC closing delimiter")

print("Ever After validation passed: HTML IDs, inline JavaScript, service worker, manifest, SQL delimiter.")
