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
suggested_name=""

if [[ "$save" == "1" ]]; then
  if [[ -n "$path" ]]; then
    suggested_name="$(basename "$path")"
    if [[ -e "$path" ]]; then
      args+=("$path")
    else
      args+=("$(dirname "$path")")
    fi
  fi
elif [[ "$directory" == "1" ]]; then
  args+=(--cwd-file="${out}.cwd" "$path")
else
  args+=("$path")
fi

/usr/bin/foot --app-id=file-chooser --title="File Chooser" /usr/bin/yazi "${args[@]}"

if [[ "$save" == "1" && -s "$out" ]]; then
  IFS= read -r selected < "$out" || true
  if [[ -d "$selected" && -n "$suggested_name" ]]; then
    if [[ "$selected" == "/" ]]; then
      printf '/%s\n' "$suggested_name" > "$out"
    else
      printf '%s/%s\n' "${selected%/}" "$suggested_name" > "$out"
    fi
  fi
elif [[ "$directory" == "1" ]]; then
  if [[ ! -s "$out" && -s "${out}.cwd" ]]; then
    cat "${out}.cwd" > "$out"
  fi
  rm -f "${out}.cwd"
fi
