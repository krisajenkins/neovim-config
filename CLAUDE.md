# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a Neovim 0.12+ configuration in Lua, using the built-in `vim.pack` as the plugin manager. It leans on what core now provides (completion, LSP, folding, commenting, undotree) and adds plugins only where core has no answer. Plugins are set up eagerly at startup, except DAP and obsidian.nvim, which are set up on first use through `require('utils').lazy_setup`.

## Version Control

We use Jujutsu for version control. All commands begin with `jj`.

## Key Commands

```bash
# Format Lua code
stylua lua/ plugin/ ftplugin/ lsp/ init.lua

# Check the config still starts cleanly
nvim --headless +'lua print(vim.v.errmsg)' +qa
```

- **General build**: `<Leader>m` writes the buffer and runs `:make`
- **makeprg** is set per filetype in `ftplugin/` (e.g. `zig build`, `cabal build`)

## Work Tracking

Open work is in `TODO.md`, one `# [ ] Title` heading per item (checkmate.nvim format). When an item is done, move it to the top of `TODO_Archived.md` as `# [x]`, stamped with the date and the jj change id that resolved it, followed by a `> Resolved (date): …` note.

## Architecture

### Plugin Organization

Remote plugins are declared in `lua/config/pack.lua` (the `vim.pack.add` list), which then `require`s the per-category config modules below. Plugin configs are organized by type under `lua/plugins/`:

1. **completion.lua**: Native 0.12 autocomplete and LSP completion (no completion plugin)
2. **editing.lua**: Formatting (conform.nvim), mini.surround (on the vim-surround keys), mini.splitjoin
3. **interface.lua**: mini.nvim modules (ai, icons, clue, bracketed, jump2d, trailspace, notify, align, test), trouble.nvim, native folding options
4. **languages.lua**: Treesitter (highlighting, per-window folds, parser list), lazydev (Neovim and plugin types for lua_ls), Allium, crates.nvim (`Cargo.toml` versions and upgrades), render-markdown, otter (LSP in embedded code blocks), Toit
5. **navigation.lua**: Telescope, oil, aerial
6. **terminals.lua**: toggleterm terminals for the shell and AI agents
7. **tools.lua**: Git (neogit, gitsigns), debugging (DAP), executor, checkmate, csvview, obsidian.nvim (the `~/Work/Notes` vault)
8. **personal.lua**: Personal plugins under development (see below)
9. **email.lua**: Not a plugin: runs neomd (a TUI mail client from the nix-kris profile) in a floating toggleterm. Loaded after `terminals.lua`

Custom config scripts are auto-sourced from `plugin/`:

1. **lsp.lua**: LSP server list (`vim.lsp.enable()`) and `LspAttach` keymaps
2. **terminal.lua**: Terminal keymaps and `TermOpen` autocmd
3. **copy_filename.lua**: `:CopyFilename`
4. **sort_metrobank_statement.lua**: `:SortMetrobankStatement`
5. **vim-pipe.vim**: vendored copy of vim-pipe

Other directories: `lsp/` (one file per language server), `ftplugin/` (per-filetype options and buffer-local keymaps), `filetype.lua` (filetype detection for extensions Neovim doesn't know, or that should map differently), `lua/haskell.lua` (shared ghcid / cabal-test terminals).

### Plugin Loading

- `init.lua` sets core options, then requires `config.pack`
- `vim.pack.add()` installs anything missing and puts every plugin on the runtimepath; no extra rtp or `package.path` handling is needed
- A plugin that needs a build step (currently only telescope-fzf-native) gets one from the `PackChanged` autocmd at the top of `pack.lua`
- Remove a plugin by deleting its line from the list and running `:lua vim.pack.del({ 'name' })`, which also updates the lock file
- Lock file: `nvim-pack-lock.json`
- Local development plugins are listed in `dev_plugins` at the top of `pack.lua` and prepended to the runtimepath if the directory exists

### LSP Configuration

LSP servers are enabled with the native `vim.lsp.enable()` API in `plugin/lsp.lua`. Each server's config is a file in `lsp/`:

- Lua (lua_ls), Rust (rust_analyzer), TypeScript/JavaScript (ts_ls), Svelte (svelte)
- Haskell (hls), PureScript (purescriptls), Gleam (gleam), Erlang (elp)
- Nix (nil_ls), Zig (zls), C/C++ (clangd), Arduino (arduino_language_server)
- Python (pylsp), Java (jdtls), Toit (toit), Mojo (mojo)

Language servers and formatters are not installed by this config; they come from the user's Nix profile or each project's `flake.nix`.

### Formatting

conform.nvim, configured in `lua/plugins/editing.lua`, bound to `Œ` (Option-Shift-Q). Prefer conform's built-in formatter definitions; only add an entry under `formatters` when conform doesn't ship one or its behaviour needs to differ, and say why in a comment.

### Folding

Native, no plugin. The global default is indent folds; windows showing a buffer with a treesitter parser and a folds query are switched to `vim.treesitter.foldexpr()` by `lua/plugins/languages.lua`.

### Key Mappings

- **Leader**: `,` (comma), also the local leader
- **Escape**: `jk` in insert and terminal mode
- **`<Leader>g…`**: Telescope pickers and other "go to" tools (`gs` Neogit, `ge` diagnostics, `gm`/`gn` aerial)
- **`<Leader>d…`**: Development: DAP (`db`, `dc`, `do`, …), LSP pickers (`dd`, `ds`), and filetype-local tools (`dt`, `dg`)
- **`<Leader>a…`**: AI agent terminals
- **`<Leader>j…`**: NeoJJ (`js` status, `jl` log, `ja` annotate)
- **`<Leader>x…`**: executor.nvim
- **`<Leader>o…`**: obsidian.nvim (`oo` open note, `os` search, `on` new, `ob` backlinks)
- **`<Leader>W…`**: LSP workspace folders
- **`<Leader>w`**: Jump to character (mini.jump2d)
- **`<Leader>s`**: Fuzzy search in the current buffer
- **`<Leader>u`**: Undotree (built-in `nvim.undotree`)
- **`<Leader>m`**: Write and `:make`
- **`<Leader>M`**: Toggle the neomd mail terminal
- **`<Leader>v`**: Save everything and restart Neovim, restoring the session (for reloading a plugin under development)
- **`<C-e>`**: Toggle the shell terminal; **`<C-,>`**: toggle Claude
- **`-`**: Open the parent directory (oil)

Keymaps set from `ftplugin/` must be buffer-local (`buffer = true`).

### Development Plugins

Loaded from local checkouts by the runtimepath prepends in `lua/config/pack.lua`, and configured in `personal.lua` unless noted:

1. **neojj** (`~/Work/Tools/nvim/neojj`): Jujutsu integration
2. **oversight-nvim** (`~/Work/Tools/nvim/oversight-nvim`): Process oversight
3. **spacetime.nvim** (`~/Work/Tools/nvim/spacetime.nvim`): SpacetimeDB
4. **gh-board.nvim** (`~/Work/Tools/nvim/gh-board.nvim`): GitHub project board viewer
5. **neogit** (`~/Work/ThirdParty/neogit`): a local checkout of upstream, configured in `tools.lua`
6. **canon-languages** (`~/Work/Tools/canon-languages/nvim`): language support, no setup call

A checkout that isn't present is skipped, so the config still starts on a machine without them. Configure a dev plugin through `require('utils').with_plugin(name, function(plugin) … end)` rather than a bare `require`, and keep its keymaps inside that callback.

# Finding Plugins

https://github.com/rockerBOO/awesome-neovim is a good place to look for new plugins.
