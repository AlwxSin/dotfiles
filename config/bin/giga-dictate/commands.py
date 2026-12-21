"""Render cumulative ASR results, keeping unfinished command prefixes private."""
import re
import tomllib
from pathlib import Path


def words(s):
    return re.findall(r"[\w]+|#+", s.casefold().replace("ё", "е"))


def load():
    with Path(__file__).with_name("commands.toml").open("rb") as f:
        table = tomllib.load(f)["commands"]
    return {tuple(words(k)): v for k, v in table.items()}


def render(text, table, final=False):
    tokens = list(re.finditer(r"\w+|#+", text))
    keys = words(text)
    out = ""
    pos = i = 0
    literal = False
    after_command = False
    open_quotes = set()
    while i < len(tokens):
        token = tokens[i]
        gap = text[pos:token.start()]
        if after_command:
            gap = gap.lstrip(".,!?…:; ")
            if out and not out.endswith(("(", "«", "\n")) and out[-1] not in open_quotes:
                gap = " " + gap
        # The recognizer can still extend the last token, e.g. GitH -> GitHub.
        end = len(keys) - (not final and tokens[-1].end() == len(text))
        if i >= end:
            break
        if not literal and keys[i] == "буквально":
            literal = True
            pos = token.end()
            i += 1
            continue
        candidates = [k for k in table if k[0] == keys[i]]
        available = tuple(keys[i:end])
        if not final and any(len(k) > len(available) and k[:len(available)] == available
                             for k in candidates):
            break
        match = max((k for k in candidates if available[:len(k)] == k),
                    key=len, default=None)
        length = len(match) if match else 1
        pos = tokens[i + length - 1].end()
        if match and not literal:
            value = table[match]
            if value in ('"', "`"):
                if value in open_quotes:
                    gap = ""
                open_quotes.symmetric_difference_update([value])
            elif value.startswith(("\n", ".", ",", "!", "?", ":", ";", "…", ")", "»")):
                gap = ""
            elif value.startswith("#") and out.endswith("#"):
                gap = ""
            out += gap + value
            after_command = True
        else:
            out += gap + text[token.start():pos]
            after_command = False
        literal = False
        i += length
    if final and not after_command:
        out += text[pos:]
    return out.lstrip(" ")


def enter_phrase():
    with Path(__file__).with_name("commands.toml").open("rb") as f:
        return tomllib.load(f).get("actions", {}).get("enter", "").strip()


def split_enter(text, phrase):
    """Hold back a possible final command, even when ASR adds punctuation."""
    if not phrase:
        return text, False
    match = re.search(r"(?<!\S)" + re.escape(phrase) + r"[.,!?…;:]*\s*\Z", text, re.I)
    if not match:
        return text, False
    prefix = text[:match.start()].rstrip()
    if re.search(r"\bбуквально[.,!?…;:]*$", prefix, re.I):
        return text, False
    return prefix, True
