# Repository map

This repository manages personal configuration across different machines. The current layout separates universal files, application configs, display-server-specific config, and per-host overrides.

## Installer

`install` is the main script.

- Safe by default: without flags it only prints a dry run.
- `--write` performs linking.
- `--force` removes conflicting destinations before linking.
- `--shell=bash|fish|xonsh|zsh` overrides shell detection.
- `--display=x11|wayland|cli` overrides display detection.
- Host detection always uses `$HOSTNAME`.

The installer records the checkout path in `~/.envFolder`, links universal dotfiles from `home/`, configures the detected shell, then links generic and display-specific app configs.

## Top-level layout

- `home/` — universal files linked into `$HOME` as dotfiles, e.g. `home/gitconfig` -> `~/.gitconfig`.
- `app/` — display-agnostic application configs linked into `~/.config/<app>`.
- `display/` — display-specific config:
  - `display/cli/` for headless/CLI machines.
  - `display/x11/home/` for X11 home dotfiles.
  - `display/x11/app/` for X11 app configs such as i3.
  - `display/wayland/` for Wayland configs such as Hyprland and Waybar.
- `host/common/` — shared shell configuration, completions, autoload snippets, and functions.
- `host/<hostname>/` — machine-specific shell/display overrides and autoload snippets.
- `install-required-apps.sh` and `install-optional-apps.sh` — package installation helpers; currently Arch/yay-oriented.
- `apps.to.install.on.new.machines.md` and `cool.npm.global.packages.md` — human-maintained package notes.
- `tmp/` — scratch area; ignore

## Shell configuration conventions

- Bash is the most complete shell path today.
- `host/common/bash/bashrc` sources shared autoload scripts from `host/common/bash/autoload/*.sh`, then host-specific scripts from `host/$HOSTNAME/bash/autoload/*.sh`.
- Shared Bash functions live in `host/common/bash/functions/`.
- Node is managed by fnm, initialized defensively in the main bashrc. No mise activation is loaded. Cygnus `autoload/path.sh` strips inherited mise runtime/shim paths and exported activation markers, including for uwsm sessions.
- Cygnus reuses `host/cygnus/bash/autoload/pnpm.sh` for pnpm. `90-opencode.sh` and `91-gentle-ai.sh` preserve app launcher paths, with Gentle AI ahead of OpenCode.
- Run `bash tests/shell-environments.sh` to check Node ownership and app environment ordering. Open a new terminal after changes; existing processes retain their inherited environment.
- Shared Bash completions live in `host/common/bash/completions/`.
- `fish`, `xonsh`, and `zsh` directories exist as structure/placeholders, with xonsh having some shared scripts.

## Linking model

The installer uses hard links for files and symlinks for directories. Existing files are skipped unless already linked or `--force` is supplied. Stale symlinks are replaced.

## Omarchy Quattro overrides

Keep Quattro's packaged bootstrap and link these individual user files; do not relink the parked Omarchy 3 Hyprland directory over the live one. These links are managed separately from `./install`.

| Checkout source | Live symlink |
| --- | --- |
| `display/wayland/hypr/quattro/bindings.lua` | `~/.config/hypr/bindings.lua` |
| `display/wayland/hypr/quattro/input.lua` | `~/.config/hypr/input.lua` |
| `display/wayland/hypr/quattro/looknfeel.lua` | `~/.config/hypr/looknfeel.lua` |
| `display/wayland/hypr/quattro/monitors.lua` | `~/.config/hypr/monitors.lua` |
| `display/wayland/omarchy/shell.json` | `~/.config/omarchy/shell.json` |
| `display/wayland/omarchy/shell.toml` | `~/.config/omarchy/shell.toml` |
| `display/wayland/omarchy/mimeapps.list` | `~/.config/mimeapps.list` |
| `display/wayland/omarchy/plugins/flc.clock/` | `~/.config/omarchy/plugins/flc.clock` |
| `display/wayland/omarchy/plugins/flc.weather/` | `~/.config/omarchy/plugins/flc.weather` |
| `display/wayland/omarchy/bar/system-stats.py` | `~/.config/omarchy/bar/system-stats.py` |
| `display/wayland/omarchy/bar/ip-address.py` | `~/.config/omarchy/bar/ip-address.py` |

The `flc.system-stats` command widget reads local load, memory, `/` disk space, and CPU temperature every five seconds. Test its output with `python3 display/wayland/omarchy/bar/system-stats.py`. It does not collect IP addresses or contact the network. Separate `flc.local-ip` and `flc.public-ip` widgets use `ip-address.py`: local IP comes from the routing table every 10 seconds, while public IP is retrieved over HTTPS from `ifconfig.me` every five minutes. An unavailable address displays as a dash.

The `flc.clock` widget subclasses the packaged Omarchy clock to fix the timestamp in Argentine Spanish and disable format cycling. The `flc.weather` widget hosts the packaged weather panel so the icon and temperature share its location, units, and refresh. After a shell upgrade, preview these widgets with `omarchy agent look plugin <source-directory>`.

To change the browser without replacing the live MIME symlink, run `XDG_CONFIG_HOME="$PWD/display/wayland/omarchy" omarchy default browser <browser>` from the checkout root. Leave `~/.config/hyprland-mimeapps.list` in place: its HTTP(S) entries route links to Omarchy, which launches the browser selected in `mimeapps.list`.

Edit the checkout sources. If an Omarchy UI action or upgrade writes configuration, verify that the live paths still resolve to the checkout before editing again. Use `omarchy debug idle 0` to check the running idle values.

Run `bash tests/quattro-lua.sh` for LuaLS errors and warnings. The check uses Hyprland's packaged stubs and the available `lua-language-server` (on `PATH`, installed by Mason, or specified by `LUA_LANGUAGE_SERVER`). Open `display/wayland/hypr/quattro/` as the LuaLS workspace in an editor to pick up the same types. The check excludes the parked Omarchy 3 modules.

## Current caveats

- README and older notes may describe the pre-refactor layout; prefer this document plus the current `install` script.
- Some scripts still assume specific hosts or tools; keep new shared snippets portable and guarded with `command -v` checks.
- Package install helpers are not yet fully integrated with the new installer flow.
