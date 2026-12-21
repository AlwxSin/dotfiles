#!/usr/bin/env python3
"""Attach the exact Codex resume command to each matching resurrect snapshot row."""
import os
from pathlib import Path
import re
import sqlite3
import sys
import tempfile
from uuid import UUID

snapshot = Path(sys.argv[1])
home = Path(os.environ.get("CODEX_HOME") or Path.home() / ".codex")
# Codex displays the first 29 UUID characters followed by three dots in its title.
suffix = re.compile(rb"(?:^| \| )([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{5})(?:\.\.\.|[0-9a-f]{7})$")
rows = snapshot.read_bytes().splitlines(keepends=True)
database = home / "state_5.sqlite"
if not database.is_file():
    sys.exit(0)
changed = False
with sqlite3.connect(database.as_uri() + "?mode=ro", uri=True) as db:
    for index, row in enumerate(rows):
        fields = row.rstrip(b"\n").split(b"\t", 10)
        if len(fields) != 11 or fields[0] != b"pane" or fields[9] != b"codex":
            continue
        match = suffix.search(fields[6])
        if not match:
            continue
        ids = db.execute("SELECT id FROM threads WHERE id GLOB ? LIMIT 2",
                         (match[1].decode() + "*",)).fetchall()
        if len(ids) == 1 and str(UUID(ids[0][0])) == ids[0][0]:
            fields[10] = b":codex-saved-thread " + ids[0][0].encode("ascii")
            rows[index] = b"\t".join(fields) + b"\n"
            changed = True
if changed:
    with tempfile.NamedTemporaryFile(dir=snapshot.parent, delete=False) as out:
        out.writelines(rows)
    os.replace(out.name, snapshot)
