# Archived TODO items

Completed items, most recent first. Each is stamped with the date and the jj
change id that resolved it.

---

*Archived: 2026-07-07 (change tnonqnxq)*

# [x] Move markdown highlight links out of ftplugin/markdown.lua

`ftplugin/markdown.lua` calls `vim.api.nvim_set_hl(0, …)` for five highlight
groups. These are global highlights re-applied on every markdown buffer open —
they affect all buffers and would be wiped by a `:colorscheme` change until
the next markdown file is opened. Move them next to the other highlight
customisations in `init.lua` (or into a `ColorScheme` autocmd), leaving the
ftplugin with just the buffer-local spell settings.
