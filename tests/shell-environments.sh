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
printf '%s\n' 'PASS: mise-free startup/PATH, pnpm reuse, and launcher precedence'
