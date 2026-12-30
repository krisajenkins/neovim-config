# [ ] Reconcile the PureScript formatter: purty vs purs-tidy

`lua/plugins/editing.lua` maps `purescript = { 'purs_tidy' }` in conform, yet
still defines an unused `purty` formatter entry, and
`lsp/purescriptls.lua` sets `formatter = 'purty'`. purty is abandoned; pick
purs-tidy, delete the dead `purty` conform entry, and update the LSP setting
to match so LSP-driven formatting and conform agree.

# [ ] Replace nvim-dap-ui with nvim-dap-view

igorlfs/nvim-dap-view is the lighter modern UI for nvim-dap and has no
nvim-nio dependency, so it drops two plugins.

# [ ] Plugins to try

- julienvincent/hunk.nvim: diff editor for `jj split` / `jj squash -i` inside
  Neovim; complements NeoJJ.
- saecki/crates.nvim: inline versions, features and upgrades in `Cargo.toml`.
- stevearc/quicker.nvim: editable quickfix list (pairs with
  `grepprg` and the auto-`cwindow`).
- MagicDuck/grug-far.nvim: ripgrep-backed project search and replace.
- nvim-treesitter/nvim-treesitter-textobjects: queries for function/class
  textobjects via `mini.ai`'s `gen_spec.treesitter`.
- swaits/zellij-nav.nvim: one set of `<C-h/j/k/l>` across Neovim splits and
  Zellij panes.
- mfussenegger/nvim-lint: linter counterpart to conform (statix, shellcheck,
  actionlint).

# [ ] Consider lazy-loading the remaining slow plugin configs

DAP and obsidian.nvim are now set up on first use (2026-12-30, via
`lazy_setup` in `lua/utils.lua`), which took about a quarter off startup.
executor and the agent terminals are the remaining candidates; re-measure
first.
