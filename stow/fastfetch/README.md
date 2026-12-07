# fastfetch

`~/.config/fastfetch/config.jsonc`: what a new terminal window shows (started from `stow/zsh/.zshrc`;
the drop-down terminal skips it, `NO_FASTFETCH=1`).

Order (12-07): title → **system** (OS, Kernel, Uptime) → **hardware** (CPU, GPU, Memory, Swap, Disk `/`, IP) →
**desktop** (WM, Shell, Terminal, Font = the terminal's font, Display per monitor) → colors.
Blank lines between the groups, keys aligned. Left out of the default list: Host (only the board name),
Packages (the count of everything installed says little), Theme, Cursor (fixed by this repo), Locale.

Look (12-07): a tree — group names in bold blue, items under them with gray `├─` / `└─`, names in blue, values
aligned, no icons (Nerd icons per line and a line down the left were tried: busier). One blue only (`94`):
with Ghostty's `bold-is-bright`, bold blue and plain blue were two different colors. The logo and the two-row
color palette are fastfetch's own (kept: the iconic part).

Install: `stow -d ~/.config/desktop-baseline/stow -t ~ fastfetch`. Try changes: `fastfetch` (no restart).
Modules: `fastfetch --list-modules`; format fields: `fastfetch -h <module>-format`.
