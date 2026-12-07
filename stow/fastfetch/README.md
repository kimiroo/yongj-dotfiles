# fastfetch

`~/.config/fastfetch/config.jsonc`: what a new terminal window shows (started from `stow/zsh/.zshrc`;
the drop-down terminal skips it, `NO_FASTFETCH=1`).

Order (12-07): title → **system** (OS, Kernel, Uptime) → **hardware** (CPU, GPU, Memory, Swap, Disk `/`, IP) →
**desktop** (WM, Shell, Terminal, Font = the terminal's font, Display per monitor) → colors.
Blank lines between the groups, keys aligned. Left out of the default list: Host (only the board name),
Packages (the count of everything installed says little), Theme, Cursor (fixed by this repo), Locale.

Look (12-07): `user@host`, a blank line, then the groups in bold cyan (`user@host` cyan too) with their items indented two spaces as a
tree (gray `├─` / `└─`), item names blue, values aligned, no icons. Tried and dropped: Nerd icons per line, a
line down the left, tree lines from `user@host` (all busier). Bright colors only (`94` blue for items,
`96` cyan for user@host and groups): with Ghostty's `bold-is-bright`, bold and plain blue were two different blues. The logo and the two-row color palette
are fastfetch's own (kept: the iconic part).

Install: `stow -d ~/.config/desktop-baseline/stow -t ~ fastfetch`. Try changes: `fastfetch` (no restart).
Modules: `fastfetch --list-modules`; format fields: `fastfetch -h <module>-format`.
