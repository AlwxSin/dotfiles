#!/usr/bin/env bash
# Install only BiVox ASR and a private copy of wtype. No system services.
set -euo pipefail
umask 077
root="${XDG_DATA_HOME:-$HOME/.local/share}"
dest="$root/giga-dictate"
if [[ -e "$dest" ]]; then
    echo "$dest already exists" >&2
    exit 1
fi
mkdir -p "$root"
stage=$(mktemp -d "$root/.giga-dictate.XXXXXX")
cache=$(mktemp -d)
keyboard_builder="$(dirname "$(realpath "$0")")/build-keyboard.sh"
trap 'rm -rf -- "$stage" "$cache"' EXIT
cd "${1:-$cache}"
if [[ $# == 0 ]]; then
    gh release download v0.2.27 -R DirectX/bivox -p 'bivox_0.2.27_amd64.deb'
    gh release download v0.2.13 -R DirectX/bivox -p 'bivox-models-ru-en_0.2.8_all.deb'
    for file in decoder.onnx joint.onnx; do
        curl -fsSL "https://huggingface.co/Valeriy-P/gigaam-dev-onnx/resolve/main/$file" -o "$file"
    done
fi
sha256sum -c - <<'SUMS'
ccf09aea55544c9c19cb0636cc9550324c9ed622d8733be0a53e5a213961367b  bivox_0.2.27_amd64.deb
338aef09d84d7ff98ee961df22e741f4a301b7675598e94bf58b044806efb9a0  bivox-models-ru-en_0.2.8_all.deb
5e3b500594b98b787a0dcb3c81863ab41567cc3ea6c27ccc619f7063cd02af36  decoder.onnx
cfb85e0b0813825d0e6b29faa63fece0239e99c90fac5cb87f21cf0344c24445  joint.onnx
SUMS
bsdtar -xOf bivox_0.2.27_amd64.deb data.tar.zst |
    bsdtar -xf - -C "$stage" ./usr/bin/bivox-asr-worker
bsdtar -xOf bivox-models-ru-en_0.2.8_all.deb data.tar.zst |
    bsdtar -xf - -C "$stage" ./usr/share/bivox/models-ru-en
"$keyboard_builder" "$stage"
mv "$stage"/usr/bin/* "$stage/"
mv "$stage/usr/share/bivox/models-ru-en" "$stage/models"
heads="$stage/models/onnx/streaming"
cp decoder.onnx "$heads/v4_rnnt_dynamic_e2e_decoder.onnx"
if [[ $# == 0 ]]; then
    pip install --target "$cache/lib" --only-binary=:all: onnx==1.24.0
    PYTHONPATH="$cache/lib" python - <<'PY'
import onnx
model = onnx.load("joint.onnx")
# BiVox evaluates eight frames in one pass. The math already broadcasts.
graph = model.graph
graph.input[0].type.tensor_type.shape.dim[2].dim_param = "frames"
graph.output[0].type.tensor_type.shape.dim[1].dim_param = "frames"
del graph.value_info[:]
onnx.checker.check_model(model, full_check=True)
onnx.save(model, "joint_stream.onnx")
PY
fi
echo '3848643c76b688d1a755653bd9b073536674a8de77e211d1b3a1239219a87ae7  joint_stream.onnx' | sha256sum -c -
cp joint_stream.onnx "$heads/v4_rnnt_dynamic_e2e_joint.onnx"
mkdir "$stage/input"
# Let the controller own the microphone and buffer audio during model startup.
printf '#!/bin/sh\nexec /usr/bin/cat\n' > "$stage/input/pw-record"
chmod +x "$stage/input/pw-record"
mv -T "$stage" "$dest"
