"""Format live Codex panes for fzf. Keep the pane ID in a hidden field."""
import json
import os
from pathlib import Path
import re
import sqlite3
import subprocess
import unicodedata

def width(text):
    return sum(0 if unicodedata.combining(c) else
               2 if unicodedata.east_asian_width(c) in ('W', 'F') else 1 for c in text)

def turn_state(db, prefix):
    if not db or not prefix:
        return '—'
    try:
        paths = db.execute('SELECT rollout_path FROM threads WHERE id GLOB ? LIMIT 2',
                           (prefix + '*',)).fetchall()
        if len(paths) != 1:
            return '—'
        # Read backwards until the latest turn boundary, even for long-running turns.
        with open(paths[0][0], 'rb') as f:
            pos = f.seek(0, 2)
            fragment = b''
            while pos:
                length = min(pos, 65536)
                pos -= length
                f.seek(pos)
                lines = (f.read(length) + fragment).split(b'\n')
                fragment = lines.pop(0) if pos else b''
                for line in reversed(lines):
                    if not any(k in line for k in (b'"task_started"', b'"task_complete"', b'"turn_aborted"')):
                        continue
                    try:
                        event = json.loads(line)
                    except ValueError:
                        continue
                    if event.get('type') == 'event_msg':
                        state = {'task_started':'busy', 'task_complete':'idle', 'turn_aborted':'idle'}.get(event['payload'].get('type'))
                        if state:
                            return state
    except (OSError, sqlite3.Error):
        pass
    return '—'

home = Path(os.environ.get('CODEX_HOME') or Path.home() / '.codex')
try:
    db = sqlite3.connect((home / 'state_5.sqlite').as_uri() + '?mode=ro', uri=True)
except sqlite3.Error:
    db = None

result = subprocess.run(['tmux','list-panes','-a','-f',
    '#{&&:#{==:#{pane_dead},0},#{==:#{pane_current_command},codex}}',
    '-F','#{pane_id}\t#{session_name}\t#{pane_title}'], capture_output=True, text=True)
rows = []
for line in result.stdout.splitlines():
    pane, workspace, title = line.split('\t', 2)
    match = re.search(r'(?:^| \| )([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{5})(?:\.\.\.|[0-9a-f]{7})$', title)
    state = turn_state(db, match[1] if match else None)
    if match:
        title = title[:match.start()].rsplit(' | ', 1)[0]
    rows.append((pane, workspace, title or 'Codex', state))

column = max((width(row[1]) for row in rows), default=0)
for pane, workspace, title, state in rows:
    color = {'idle':32, 'busy':33}.get(state, 90)
    padding = ' ' * (column - width(workspace))
    print(f'{pane}\t  \033[{color}m{state:<6}\033[0m \033[36m{workspace}{padding}\033[0m  {title}')
