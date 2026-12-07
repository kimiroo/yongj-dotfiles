# fastfetch

`~/.config/fastfetch/config.jsonc`: what a new terminal window shows (started from `stow/zsh/.zshrc`;
the drop-down terminal skips it, `NO_FASTFETCH=1`).

Order (12-07): title → **system** (OS, Kernel, Uptime, Packages) → **desktop** (WM, Shell, Terminal, Font = the
terminal's font, Display per monitor) → **hardware** (CPU, GPU, Memory, Swap, Disk `/`, IP) → colors.
Blank lines between the groups, keys aligned. Left out of the default list: Host (only the board name),
Theme, Cursor (fixed by this repo), Locale.

Install: `stow -d ~/.config/desktop-baseline/stow -t ~ fastfetch`. Try changes: `fastfetch` (no restart).
Modules: `fastfetch --list-modules`; format fields: `fastfetch -h <module>-format`.
