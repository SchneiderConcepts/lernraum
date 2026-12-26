#!/usr/bin/env bash
# Install an isolated, user-local reader. Network access is confined to setup.
set -euo pipefail
umask 077
root="${XDG_DATA_HOME:-$HOME/.local/share}/lernraum/voices"
name=de_DE-thorsten_cc0-medium.onnx
source_url=https://huggingface.co/Thorsten-Voice/Piper-Thorsten-CC0/resolve/9beb8542b91ec176ad58adbf9f6085f96b6caa17/onnx
[[ "$root" = /* && $(uname -s) = Linux ]]
mkdir -p "$root"
work=$(mktemp -d "$root/.prepare.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
cd "$work"
for file in "$name" "$name.json"; do
  if [[ -f "../$file" ]]; then
    cp "../$file" .
  else
    curl -fsSL --proto '=https' --proto-redir '=https' --retry 2 "$source_url/$file" -o "$file"
  fi
done
sha256sum -c <<EOF
3fb6d89734bba7b995e398955722a1aae8ccd237bf64ed67f5256f79300fb62f  $name
d5909431612ff35daa899ed89c26fffa0de037a64559a9e4aecd80c7fddb9c41  $name.json
EOF
engine="$root/engine"
if [[ ! -e "$engine" ]]; then
  python3 -m venv "$engine"
fi
if [[ ! -x "$engine/bin/piper" ]]; then
  "$engine/bin/python" -m pip install --only-binary=:all: piper-tts==1.9.2
fi
echo 'Wie viele Würfel siehst du?' | "$engine/bin/piper" -m "$work/$name" -f check.wav
python3 -c 'import wave; assert wave.open("check.wav").getnframes() > 1000'
for file in "$name" "$name.json"; do
  if [[ ! -e "../$file" ]]; then mv -n "$file" ..; fi
done
printf 'Offline-Stimme bereit in %s\n' "$root"
