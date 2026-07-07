# [ ] Fix terminal keymaps never being applied in plugin/terminal.lua

The `TermOpen` autocmd in `plugin/terminal.lua` defines
`_G.set_terminal_keymaps()` but never calls it, so none of the terminal-mode
keymaps (`jk` to escape, `<C-h/j/k/l>` window navigation, `<C-w>`) are ever
set. Fix: drop the `_G` function wrapper entirely and set the buffer-local
keymaps directly in the autocmd callback, using `{ buffer = ev.buf }` (the
callback receives an `ev` argument) rather than `buffer = 0`.

# [ ] Fix broken commentstring escaping in ftplugin/lua.lua

`ftplugin/lua.lua` sets `vim.bo.commentstring = '--\\ %s'`. In a Lua string
`'\\'` is a literal backslash, so the commentstring becomes `--\ %s` and
commenting inserts a stray backslash. The `set commentstring=--\ %s` escaping
convention only applies to vimscript `:set`. Fix: `vim.bo.commentstring =
'-- %s'`. Also in this file: `require('mini.test').setup()` runs on every Lua
buffer; move the setup call into `lua/plugins/` (or guard it) so it runs once,
keeping only the keymap in the ftplugin.

# [ ] Resolve the dead telescope 'fzf' extension load

`lua/plugins/navigation.lua` calls `pcall(telescope.load_extension, 'fzf')`
but telescope-fzf-native.nvim is not in the `vim.pack.add` list in
`lua/config/pack.lua`, so the pcall silently fails every startup. Either add
`https://github.com/nvim-telescope/telescope-fzf-native.nvim` to the plugin
list (note it needs a `make` build step, which vim.pack doesn't run — a
post-install hook or manual step would be needed) or remove the load line.
While in that file, fix the copy-paste description on the `gk` mapping: it
says '[B]uffer finder' but it opens the keymaps picker.

> ⚠ Needs a decision: install fzf-native (faster sorting, but requires a
> build step outside vim.pack) or just delete the line?

# [ ] Reconcile the PureScript formatter: purty vs purs-tidy

`lua/plugins/editing.lua` maps `purescript = { 'purs_tidy' }` in conform, yet
still defines an unused `purty` formatter entry, and
`lsp/purescriptls.lua` sets `formatter = 'purty'`. Pick one (purs-tidy is the
maintained choice), delete the dead `purty` conform entry, and update the LSP
setting to match so LSP-driven formatting and conform agree.

# [ ] Guard dev-plugin loading against missing directories

`lua/config/pack.lua` unconditionally prepends four dev-plugin paths
(`~/Work/ThirdParty/neogit`, `~/Work/Tools/nvim/…`, `~/Work/Tools/canon-languages/nvim`)
to the runtimepath, and `lua/plugins/personal.lua` and
`lua/plugins/tools.lua` then `require()` them unguarded — on a machine where
those checkouts don't exist, startup dies with an error. nvim-allium already
has the right pattern (`pcall(require, …)` in `lua/plugins/languages.lua`).
Fix: only prepend paths that pass `vim.fn.isdirectory()`, and wrap the
`require('oversight')`, `require('neojj')`, and `require('neogit')` setups in
guards that skip (or notify) when absent. One hardcoded path
(`/Users/krisjenkins/Work/ThirdParty/neogit`) should also use `~` expansion
like its siblings.

# [ ] Investigate the redundant rtp/package.path loop in pack.lua

`lua/config/pack.lua` follows `vim.pack.add(plugins)` with a loop that
re-prepends every plugin's directory to the runtimepath and splices its `lua/`
dir into `package.path`. `vim.pack.add()` already puts plugins on the rtp (and
`require` resolves through the rtp), so this loop looks redundant — and it has
side effects: duplicate rtp entries and prepend-order changes can alter
`plugin/` and `after/` sourcing precedence. Test removing the whole loop
(start nvim, confirm all `require('plugins.…')` configs still load and plugins
work). If something genuinely breaks without it, replace the loop with a
comment explaining exactly which plugin needs it and why.

# [ ] Isolate the private vim._core.ui2 API usage

`init.lua` calls `require('vim._core.ui2').enable({})` — a private, unstable
Neovim module (the `_core` namespace carries no compatibility guarantee, and
this is the experimental message-UI). It works on 0.12.4 today but is likely
to break on upgrade. Wrap it in `pcall` with a `vim.notify` fallback so a
future nightly/stable bump degrades gracefully instead of aborting init, and
add a short comment noting it's experimental and where it came from.
