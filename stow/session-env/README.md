# session-env

`~/.config/environment.d/`: environment for the **systemd user manager** (all user services: Quickshell,
wine-sni-bridge, portals...). Read when the user manager starts, i.e. at login (`man environment.d`).

- `10-local-bin.conf`: `~/.local/bin` first in PATH (12-07). yazi, starship etc. live there; before, only zsh added
  it, so the launcher's "open folder" (Quickshell → `gio open` → `yazi.desktop` → `ghostty -e yazi`) failed.
  The Mango session gets the same from `/usr/local/bin/mango-session`.
- Graphics variables (NVIDIA `WLR_*`) would also go here, not in Mango's `env=` (that is applied too late).

Install: `stow -d ~/.config/desktop-baseline/stow -t ~ session-env`, then log in again.
Check: `systemctl --user show-environment | grep ^PATH=`.
