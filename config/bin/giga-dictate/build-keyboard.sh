#!/usr/bin/env bash
# Build the private streaming input helper from a pinned wtype 0.5.
set -euo pipefail
out=$(realpath "$1")
src=$(dirname "$(realpath "$0")")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
rev=4b9cc29664f178cf380ccfe7f98405d38dffda3c
for file in main.c protocol/virtual-keyboard-unstable-v1.xml LICENSE; do
    gh api "repos/atx/wtype/contents/$file?ref=$rev" --jq .content | base64 -d > "${file##*/}"
done
sha256sum -c - <<'SUMS'
d14c28625a60e3bf69349349e8e7dc31db0b6928ce82f413982659d5312cbe8f  main.c
7ad7870003ecd592cae47dc19d277a609b7f18fd7b7be012623cf3225a7294f5  virtual-keyboard-unstable-v1.xml
e8bd6bac1b3ba6253625830bceb30c5340f74f4bc898d1bd5450596cbd8224f0  LICENSE
SUMS
wayland-scanner client-header virtual-keyboard-unstable-v1.xml virtual-keyboard-unstable-v1-client-protocol.h
wayland-scanner private-code virtual-keyboard-unstable-v1.xml protocol.c
# Reserve physical Enter (evdev 28) as the first entry. Keep upstream's
# printable-only codes for everything else, including the first letter.
sed '/^static const unsigned int text_keycodes\[\] = {/a\    28,
     /^int main/i\#include "stream.c"
     s/upload_keymap(\&wtype);/stream_text(\&wtype);/
     /run_commands(\&wtype);/d' main.c > local.c
cc -O2 -I"$src" local.c protocol.c -lwayland-client -lxkbcommon -o wtype-stream
install -Dm644 LICENSE "$out/usr/share/licenses/wtype-stream/LICENSE"
install -m755 wtype-stream "$out/wtype-stream.new"
mv -f "$out/wtype-stream.new" "$out/wtype-stream"
