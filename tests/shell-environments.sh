#!/usr/bin/env bash
# Run from any directory: bash tests/shell-environments.sh
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

# Remove inherited mise paths/markers without losing unrelated PATH entries.
ROOT="$root" bash --noprofile --norc <<'BASH'
set -euo pipefail
export HOME=/test-home PATH=/test-home/.local/share/mise/shims:/usr/bin:/test-home/.local/share/mise/installs/node/old/bin:/keep/bin
export MISE_SHELL=bash __MISE_SESSION=stale MISE_DISABLE_TOOLS=node
source "$ROOT/host/cygnus/bash/autoload/path.sh"
[[ "$PATH" == /test-home/.local/share/omarchy/bin:/usr/bin:/keep/bin:/test-home/.local/bin:/test-home/bin/public:/test-home/bin/private ]]
[[ ! ${MISE_SHELL+x} && ! ${__MISE_SESSION+x} && ! ${MISE_DISABLE_TOOLS+x} ]]
# Bash startup must not activate mise or source the removed exclusion snippet.
! grep -Eq 'mise activate|autoload/fnm.sh' "$ROOT/host/common/bash/bashrc"
BASH

# cd and zd share smart navigation and Node switching, without fnm's cd alias.
ROOT="$root" bash --noprofile --norc <<'BASH'
set -eo pipefail
fixture=$(mktemp -d)
trap 'command rm -rf "$fixture"' EXIT
mkdir -p "$fixture/plain" "$fixture/node-project"
zoxide() { :; }
z() { [[ "$1" == rocky ]] && builtin cd "$fixture/node-project"; }
fnm() { printf '%s:%s\n' "$PWD" "$*" >> "$fixture/fnm-calls"; }
export TERM=xterm COLUMNS=80
source "$ROOT/host/cygnus/bash/autoload/alias.sh"
shopt -s expand_aliases
[[ $(alias cd) == "alias cd='zd'" ]]
! grep -q -- '--use-on-cd' "$ROOT/host/common/bash/bashrc"
for marker in .node-version .nvmrc package.json; do
  touch "$fixture/node-project/$marker"
  cd "$fixture/plain"
  cd rocky >/dev/null
  [[ "$PWD" == "$fixture/node-project" ]]
  command rm "$fixture/node-project/$marker"
done
[[ $(wc -l < "$fixture/fnm-calls") == 3 ]]
grep -q ':use --silent-if-unchanged$' "$fixture/fnm-calls"
zd "$fixture/plain"
if cd nonexistent-smart-query >/dev/null 2>&1; then exit 1; fi
[[ "$PWD" == "$fixture/plain" ]]
[[ $(wc -l < "$fixture/fnm-calls") == 3 ]]
BASH

# Preserve the live bashrc's app paths and Gentle AI launcher precedence.
ROOT="$root" bash --noprofile --norc <<'BASH'
set -euo pipefail
export HOME=/test-home PATH=/usr/bin
source "$ROOT/host/cygnus/bash/autoload/pnpm.sh"
[[ "$PNPM_HOME" == /home/flc/.local/share/pnpm ]]
[[ "$PATH" == /home/flc/.local/share/pnpm/bin:/usr/bin ]]
source "$ROOT/host/cygnus/bash/autoload/pnpm.sh"
[[ "$PATH" == /home/flc/.local/share/pnpm/bin:/usr/bin ]]
for file in "$ROOT"/host/cygnus/bash/autoload/9*.sh; do source "$file"; done
[[ "$PATH" == /test-home/.gentle-ai/bin:/test-home/.opencode/bin:/home/flc/.local/share/pnpm/bin:/usr/bin ]]
for file in "$ROOT"/host/cygnus/bash/autoload/9*.sh; do source "$file"; done
[[ "$PATH" == /test-home/.gentle-ai/bin:/test-home/.opencode/bin:/home/flc/.local/share/pnpm/bin:/usr/bin ]]
# An inherited PATH can already contain both launchers in the wrong order.
export PATH=/test-home/.opencode/bin:/test-home/.gentle-ai/bin:/usr/bin
for file in "$ROOT"/host/cygnus/bash/autoload/9*.sh; do source "$file"; done
[[ "$PATH" == /test-home/.gentle-ai/bin:/test-home/.opencode/bin:/usr/bin ]]
BASH
printf '%s\n' 'PASS: mise-free startup/PATH, cd/zd Node switching, pnpm reuse, and launcher precedence'
