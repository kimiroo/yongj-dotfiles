# fastfetch

`~/.config/fastfetch/config.jsonc`: what a new terminal window shows (started from `stow/zsh/.zshrc`;
the drop-down terminal skips it, `NO_FASTFETCH=1`).

Look (12-07, back to basics after trying groups, trees, Nerd icons and box lines — all busier):
`user@host`, a row of `=`, then every item in one block: OS, Kernel, Uptime, CPU, GPU, Memory, Swap, Disk `/`,
IP, WM, Shell, Terminal, Font (the terminal's), Display. Names bright blue (`94`; with Ghostty's
`bold-is-bright` bold `34` turns into another blue), values short and alike (no versions, no percentages and
their green/yellow/red, used / total, all monitors on one Display line) — mixed lengths and colors looked jumpy.
Left out: Host (only the board name), Packages (the count says little), Theme, Cursor, Locale.
The logo and the two-row color palette are fastfetch's own. `fetch` = alias (stow/zsh).

Install: `stow -d ~/.config/desktop-baseline/stow -t ~ fastfetch`. Try changes: `fastfetch` (no restart).
Modules: `fastfetch --list-modules`; format fields: `fastfetch -h <module>-format`.
