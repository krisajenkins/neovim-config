# [ ] Remove the redundant ftplugin commentstring lines

The `commentstring` lines in `ftplugin/{kdl,nix,rescript,sql,toml,lua,haskell}.lua`
duplicate what the runtime ftplugins already set. That includes the
`vim.bo.commentstring = '--\\ %s'` in `ftplugin/lua.lua`: it looks like it
should insert a stray backslash, but the runtime's `ftplugin/lua.vim` runs
afterwards and overrides it, so the buffer ends up with `-- %s` (checked
2026-11-23). Delete them. The dhall, ledger and toit ones are needed (no
runtime ftplugin sets them), but they use `set` rather than `setlocal`, which
leaks into the global default; switch those to `vim.bo.commentstring = …`.
Also in `ftplugin/lua.lua`: `require('mini.test').setup()` runs on every Lua
buffer; move the setup call into `lua/plugins/` so it runs once, keeping only
the keymap in the ftplugin.

# [ ] Reconcile the PureScript formatter: purty vs purs-tidy

`lua/plugins/editing.lua` maps `purescript = { 'purs_tidy' }` in conform, yet
still defines an unused `purty` formatter entry, and
`lsp/purescriptls.lua` sets `formatter = 'purty'`. purty is abandoned; pick
purs-tidy, delete the dead `purty` conform entry, and update the LSP setting
to match so LSP-driven formatting and conform agree.

# [ ] Guard dev-plugin loading against missing directories

`lua/config/pack.lua` unconditionally prepends the dev-plugin paths
(`~/Work/ThirdParty/neogit`, `~/Work/Tools/nvim/…`, `~/Work/Tools/canon-languages/nvim`)
to the runtimepath, and `lua/plugins/personal.lua` and
`lua/plugins/tools.lua` then `require()` them unguarded — on a machine where
those checkouts don't exist, startup dies with an error. nvim-allium already
has the right pattern (`pcall(require, …)` in `lua/plugins/languages.lua`).
Fix: only prepend paths that pass `vim.fn.isdirectory()`, and wrap the
`require('oversight')`, `require('neojj')`, `require('spacetime')`,
`require('gh-board')` and `require('neogit')` setups in guards that skip (or
notify) when absent. One hardcoded path
(`/Users/krisjenkins/Work/ThirdParty/neogit`) should also use `~` expansion
like its siblings.

# [ ] Delete the redundant rtp/package.path loop in pack.lua

`lua/config/pack.lua` follows `vim.pack.add(plugins)` with a loop that
re-prepends every plugin's directory to the runtimepath and splices its `lua/`
dir into `package.path`. `vim.pack.add()` already does this. Verified
2026-11-23 on a scratch copy of the config with the loop removed: startup had
no errors and `:Telescope`, `:Neogit`, `:Gitsigns`, `:AerialToggle`, `:DB`,
`:Dirbuf` and the molokai colorscheme were all present. Just delete it.

# [ ] Isolate the private vim._core.ui2 API usage

`init.lua` calls `require('vim._core.ui2').enable({})` — a private, unstable
Neovim module (the `_core` namespace carries no compatibility guarantee, and
this is the experimental message-UI). It works on 0.12.5 today but is likely
to break on upgrade. Wrap it in `pcall` with a `vim.notify` fallback so a
future nightly/stable bump degrades gracefully instead of aborting init, and
add a short comment noting it's experimental and where it came from.

# [ ] Remove orphaned, unused and dead plugins and files

- blink.cmp and friendly-snippets are still on disk and in
  `nvim-pack-lock.json` but no longer declared:
  `:lua vim.pack.del({ 'blink.cmp', 'friendly-snippets' })`.
- stylua-nvim is declared but unused (conform runs stylua; upstream dead since
  2022). Remove from `pack.lua` and `vim.pack.del` it.
- nvim-tree.lua is declared but its setup is commented out in
  `lua/plugins/navigation.lua`. Remove both.
- `lua/palette.lua` is required by nothing. Delete.
- `ftplugin/telekasten.lua` maps a `:Telekasten` command that isn't installed.
  Delete.
- `ftdetect/arduino.lua`, `ftdetect/svelte.lua` and the `mojo` line in
  `filetype.lua` duplicate built-in filetype detection. Delete.

# [ ] Drop conform formatter overrides that duplicate built-ins

Most of the `formatters = {}` block in `lua/plugins/editing.lua` re-declares
formatters conform already ships: mdformat, jq, erlfmt, gleam, yamlfmt, plus
`purs-tidy`, `nixpkgs_fmt`, `zigfmt` and `mojo_format` under their built-in
names. Point `formatters_by_ft` at the built-in names and delete the
overrides. Only `dhall` has no built-in and needs to stay.

# [ ] Bring CLAUDE.md and docs/plugin-review.md up to date

`CLAUDE.md` still describes blink.cmp (completion is native 0.12 now),
mini.files and mini.statusline (neither is set up), and says `<Leader>v`
executes dev code (it restarts Neovim). `docs/plugin-review.md` (2026-01-25)
describes lazy.nvim specs and a `personal.lua` that no longer exists in that
form; delete it or regenerate it.

# [ ] Make terminals.lua table-driven

`lua/plugins/terminals.lua` has five near-identical `Terminal:new` + keymap
blocks (Claude, Gemini, Codex, OpenCode, Claude-Fable). Collapse them into one
table of `{ key, cmd, name }` and a loop, roughly 60 lines down to 15. While
there, decide between the two Claude integrations: toggleterm on `<leader>ac`
/ `<C-,>` and claudecode.nvim on `<leader>aC`.

# [ ] Fix the treesitter parser list

The `parsers` list in `lua/plugins/languages.lua` has drifted: `rust.so` is
installed but not listed, and there are no parsers for nix, python, json,
yaml, bash or zig, so those filetypes (Nix especially) fall back to regex
syntax. Add them.

# [ ] Replace dirbuf.nvim with oil.nvim

dirbuf.nvim has had no commits since 2022-10. oil.nvim (stevearc, as with
conform and aerial) is the same edit-a-directory-as-a-buffer model and takes
the same `-` mapping. This also covers what nvim-tree was for.

# [ ] Replace nvim-ufo with native folding

Core now does what ufo is configured for here:
`foldmethod=expr`, `foldexpr=v:lua.vim.treesitter.foldexpr()` (or
`vim.lsp.foldexpr()`), `foldtext=''`. Drops nvim-ufo and promise-async.

# [ ] Replace molokai with a maintained Lua colorscheme

tomasr/molokai is vimscript, last touched 2022, and has no treesitter or LSP
highlight groups, which is why `apply_highlights()` in `init.lua` exists.
Candidate: loctvl842/monokai-pro.nvim. Should let most of
`apply_highlights()` go.

# [ ] Replace markdown-preview.nvim and nvim-asciidoc-preview with live-preview.nvim

markdown-preview.nvim has been unmaintained since 2024-07.
brianhuster/live-preview.nvim is pure Lua (no Node), and previews Markdown,
AsciiDoc, HTML and SVG, so it replaces both plugins and the `npm install`
build hook in `pack.lua`.

# [ ] Replace diffview.nvim with codediff.nvim

diffview.nvim has been unmaintained since 2024-08 and is only here as
neogit's diff integration. esmuellert/codediff.nvim is the active
alternative; check the neogit checkout in `~/Work/ThirdParty/neogit` supports
it before switching.

# [ ] Replace nvim-dap-ui with nvim-dap-view

igorlfs/nvim-dap-view is the lighter modern UI for nvim-dap and has no
nvim-nio dependency, so it drops two plugins.

# [ ] Replace edit-code-block.nvim with otter.nvim

edit-code-block.nvim is stale (2023, 30 stars). jmbuhr/otter.nvim gives LSP
features inside embedded code blocks in place, rather than editing in a split.

# [ ] Point mini.nvim at its new home

The repo moved from `echasnovski/mini.nvim` to `nvim-mini/mini.nvim`; the URL
in `pack.lua` only works by redirect. Changing `src` may need a
`vim.pack.del` and re-add.

# [ ] Move off archived external tools

- nixpkgs-fmt is archived upstream; switch to `nixfmt` (built into conform).
  Affects `lua/plugins/editing.lua` and `formatprg` in `ftplugin/nix.lua`.
- erlang_ls is archived; its successor is ELP (erlang-language-platform).
  Affects `lsp/erlangls.lua`.

# [ ] Plugins to try

- julienvincent/hunk.nvim: diff editor for `jj split` / `jj squash -i` inside
  Neovim; complements NeoJJ.
- folke/lazydev.nvim: replaces the hand-rolled `workspace.library` logic in
  `lsp/lua_ls.lua` and completes APIs for plugins on the rtp.
- saecki/crates.nvim: inline versions, features and upgrades in `Cargo.toml`.
- stevearc/quicker.nvim: editable quickfix list (pairs with `:Vecgrep`,
  `grepprg` and the auto-`cwindow`).
- MagicDuck/grug-far.nvim: ripgrep-backed project search and replace.
- nvim-treesitter/nvim-treesitter-textobjects: queries for function/class
  textobjects via `mini.ai`'s `gen_spec.treesitter`.
- kristijanhusak/vim-dadbod-ui (and vim-dadbod-completion): connection drawer
  and saved queries on top of bare dadbod.
- swaits/zellij-nav.nvim: one set of `<C-h/j/k/l>` across Neovim splits and
  Zellij panes.
- mfussenegger/nvim-lint: linter counterpart to conform (statix, shellcheck,
  actionlint).
- obsidian-nvim/obsidian.nvim: vault notes in Neovim, if the Telekasten
  leftover means that's still wanted.
- mini.splitjoin and mini.surround: already installed in mini.nvim; could
  replace treesj (7ms of startup) and nvim-surround.

# [ ] Consider lazy-loading the slow plugin configs

Startup is about 109ms with everything eager. Largest chunks:
`plugins.tools` 22ms, `plugins.terminals` 14ms, `plugins.interface` 13ms;
treesj alone is 7ms. DAP, dadbod, executor and the agent terminals could all
be set up on first use.
