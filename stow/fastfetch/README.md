# fastfetch

`~/.config/fastfetch/config.jsonc`: what a new terminal window shows (started from `stow/zsh/.zshrc`;
the drop-down terminal skips it, `NO_FASTFETCH=1`).

Order (12-07): title → **system** (OS, Kernel, Uptime) → **hardware** (CPU, GPU, Memory, Swap, Disk `/`, IP) →
**desktop** (WM, Shell, Terminal, Font = the terminal's font, Display per monitor) → colors.
Blank lines between the groups, keys aligned. Left out of the default list: Host (only the board name),
Packages (the count of everything installed says little), Theme, Cursor (fixed by this repo), Locale.

Look (12-07): `user@host` in bright blue (the logo's color), a blank line, then the groups as bold white
headings; items indented two spaces as a tree: gray `├─` / `└─`, item names blue, values in the normal text
color — headings by weight, names by the accent, lines quiet. No icons. Tried and dropped: Nerd icons per line,
a line down the left, tree lines from `user@host`, cyan headings, blue headings with gray names (flat).
Values short and alike (no versions, no percentages and their green/yellow/red, used / total only, one
Display line for all monitors) — mixed lengths and colors made the list look jumpy. `94`, not `34`: with Ghostty's `bold-is-bright`, bold `34` turns into a different blue. The logo and the
two-row color palette are fastfetch's own (kept: the iconic part). `fetch` = alias for `fastfetch` (stow/zsh).

Install: `stow -d ~/.config/desktop-baseline/stow -t ~ fastfetch`. Try changes: `fastfetch` (no restart).
Modules: `fastfetch --list-modules`; format fields: `fastfetch -h <module>-format`.
