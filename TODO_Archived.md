# Archived TODO items

Completed items, most recent first. Each is stamped with the date and the jj
change id that resolved it.

---

*Archived: 2026-07-07 (change optvrxoo)*

# [x] Fix terminal keymaps never being applied in plugin/terminal.lua

The `TermOpen` autocmd in `plugin/terminal.lua` defines
`_G.set_terminal_keymaps()` but never calls it, so none of the terminal-mode
keymaps (`jk` to escape, `<C-h/j/k/l>` window navigation, `<C-w>`) are ever
set. Fix: drop the `_G` function wrapper entirely and set the buffer-local
keymaps directly in the autocmd callback, using `{ buffer = ev.buf }` (the
callback receives an `ev` argument) rather than `buffer = 0`.

> Resolved (2026-07-07): removed the `_G.set_terminal_keymaps()` wrapper; the
> `TermOpen` callback now takes `ev` and sets the buffer-local terminal keymaps
> directly with `{ buffer = ev.buf }`, so they apply on every terminal open.

---

*Archived: 2026-07-07 (change umnpwqkn)*

# [x] Resolve the dead telescope 'fzf' extension load

`lua/plugins/navigation.lua` calls `pcall(telescope.load_extension, 'fzf')`
but telescope-fzf-native.nvim is not in the `vim.pack.add` list in
`lua/config/pack.lua`, so the pcall silently fails every startup. Either add
`https://github.com/nvim-telescope/telescope-fzf-native.nvim` to the plugin
list (note it needs a `make` build step, which vim.pack doesn't run — a
post-install hook or manual step would be needed) or remove the load line.
While in that file, fix the copy-paste description on the `gk` mapping: it
says '[B]uffer finder' but it opens the keymaps picker.

> Resolved (2026-07-07): deleted the dead `fzf` load line; the `gk` mapping
> description was already corrected to '[K]eymaps viewer' in a separate change.

---

*Archived: 2026-07-07 (change tnonqnxq)*

# [x] Move markdown highlight links out of ftplugin/markdown.lua

`ftplugin/markdown.lua` calls `vim.api.nvim_set_hl(0, …)` for five highlight
groups. These are global highlights re-applied on every markdown buffer open —
they affect all buffers and would be wiped by a `:colorscheme` change until
the next markdown file is opened. Move them next to the other highlight
customisations in `init.lua` (or into a `ColorScheme` autocmd), leaving the
ftplugin with just the buffer-local spell settings.
