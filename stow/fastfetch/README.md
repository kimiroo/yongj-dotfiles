# fastfetch

`~/.config/fastfetch/config.jsonc`: what a new terminal window shows (started from `stow/zsh/.zshrc`;
the drop-down terminal skips it, `NO_FASTFETCH=1`).

Order (12-07): title → **system** (OS, Kernel, Uptime) → **hardware** (CPU, GPU, Memory, Swap, Disk `/`, IP) →
**desktop** (WM, Shell, Terminal, Font = the terminal's font, Display per monitor) → colors.
Blank lines between the groups, keys aligned. Left out of the default list: Host (only the board name),
Packages (the count of everything installed says little), Theme, Cursor (fixed by this repo), Locale.

Look (12-07): plain, like the rest of the desktop — Nerd Font icon + name in the accent blue, values aligned,
groups split by blank lines, color dots at the end; no boxes or banners. The distro logo is fastfetch's own.
Icons (CodexMono EA Nerd): OS f30a, Kernel f17c, Uptime f0150, CPU f4bc, GPU f08ae, Memory f035b, Swap f04e1,
Disk f02ca, IP f0a5f, WM f2d2, Shell f489, Terminal f120, Font f031, Display f0379.

Install: `stow -d ~/.config/desktop-baseline/stow -t ~ fastfetch`. Try changes: `fastfetch` (no restart).
Modules: `fastfetch --list-modules`; format fields: `fastfetch -h <module>-format`.
