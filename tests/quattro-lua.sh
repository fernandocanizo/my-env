#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
if [[ -n ${LUA_LANGUAGE_SERVER:-} ]]; then
  luals=$LUA_LANGUAGE_SERVER
elif command -v lua-language-server >/dev/null; then
  luals=lua-language-server
else
  luals="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/mason/packages/lua-language-server/lua-language-server"
fi
if ! command -v "$luals" >/dev/null; then
  echo 'Install lua-language-server or set LUA_LANGUAGE_SERVER to its executable.' >&2
  exit 1
fi
if [[ ! -r /usr/share/hypr/stubs/hl.meta.lua ]]; then
  echo 'Hyprland Lua stubs missing: /usr/share/hypr/stubs/hl.meta.lua' >&2
  exit 1
fi

logs=$(mktemp -d)
trap 'rm -rf -- "$logs"' EXIT
"$luals" --check="$repo/display/wayland/hypr/quattro" --checklevel=Warning --logpath="$logs"
