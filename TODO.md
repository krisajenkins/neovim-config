# [ ] Reconcile the PureScript formatter: purty vs purs-tidy

`lua/plugins/editing.lua` maps `purescript = { 'purs_tidy' }` in conform, yet
still defines an unused `purty` formatter entry, and
`lsp/purescriptls.lua` sets `formatter = 'purty'`. purty is abandoned; pick
purs-tidy, delete the dead `purty` conform entry, and update the LSP setting
to match so LSP-driven formatting and conform agree.

# [ ] Make terminals.lua table-driven

`lua/plugins/terminals.lua` has five near-identical `Terminal:new` + keymap
blocks (Claude, Gemini, Codex, OpenCode, Claude-Fable). Collapse them into one
table of `{ key, cmd, name }` and a loop, roughly 60 lines down to 15. While
there, decide between the two Claude integrations: toggleterm on `<leader>ac`
/ `<C-,>` and claudecode.nvim on `<leader>aC`.

# [ ] Replace markdown-preview.nvim and nvim-asciidoc-preview with live-preview.nvim

markdown-preview.nvim has been unmaintained since 2024-07.
brianhuster/live-preview.nvim is pure Lua (no Node), and previews Markdown,
AsciiDoc, HTML and SVG, so it replaces both plugins and the `npm install`
build hook in `pack.lua`.

# [ ] Replace diffview.nvim with codediff.nvim

diffview.nvim has been unmaintained since 2024-08 and is only here as
neogit's diff integration. esmuellert/codediff.nvim is the active
alternative.

Blocked (checked 2026-11-23): the neogit checkout in
`~/Work/ThirdParty/neogit` does not support codediff. It is a fork sitting at
upstream's 2025-06-18 master, whose `integrations` are diffview, telescope,
fzf_lua, mini_pick and snacks only. Upstream NeogitOrg/neogit has since added
`lua/neogit/integrations/codediff.lua`. So the order is: bring the fork up to
date with upstream first (it has a staged local change to
`lua/neogit/lib/buffer.lua` to carry across), then swap the plugin here.
Swapping without that would leave neogit's diff popup with nothing to open.

# [ ] Replace nvim-dap-ui with nvim-dap-view

igorlfs/nvim-dap-view is the lighter modern UI for nvim-dap and has no
nvim-nio dependency, so it drops two plugins.

# [ ] Point mini.nvim at its new home

The repo moved from `echasnovski/mini.nvim` to `nvim-mini/mini.nvim`; the URL
in `pack.lua` only works by redirect. Changing `src` may need a
`vim.pack.del` and re-add.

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
