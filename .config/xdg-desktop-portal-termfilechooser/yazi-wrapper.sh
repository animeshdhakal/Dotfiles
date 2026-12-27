#!/usr/bin/env bash
set -euo pipefail

multiple="$1"
directory="$2"
save="$3"
path="$4"
out="$5"
debug="${6:-0}"

if [[ "$debug" == "1" ]]; then
  set -x
fi

args=(--chooser-file="$out")

if [[ "$save" == "1" ]]; then
  args+=("$path")
elif [[ "$directory" == "1" ]]; then
  args+=(--cwd-file="${out}.cwd" "$path")
else
  args+=("$path")
fi

/usr/bin/foot --app-id=file-chooser --title="File Chooser" /usr/bin/yazi "${args[@]}"

if [[ "$directory" == "1" ]]; then
  if [[ ! -s "$out" && -s "${out}.cwd" ]]; then
    cat "${out}.cwd" > "$out"
  fi
  rm -f "${out}.cwd"
fi
