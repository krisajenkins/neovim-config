# Archived TODO items

Completed items, most recent first. Each is stamped with the date and the jj
change id that resolved it.

---

*Archived: 2026-12-30 (change rlsuznxy)*

# [x] Try crates.nvim for Cargo.toml

From the "Plugins to try" list:

- saecki/crates.nvim: inline versions, features and upgrades in `Cargo.toml`.

> Resolved (2026-12-30): saecki/crates.nvim is installed and set up in
> `lua/plugins/languages.lua` with its defaults. Its in-process language
> server answers the existing LSP keys (`K`, `gra`) and native completion, so
> it needed no keymaps of its own.

---

*Archived: 2026-11-23 (change rymyvmoq)*

# [x] Try lazydev.nvim for lua_ls

From the "Plugins to try" list:

- folke/lazydev.nvim: replaces the hand-rolled `workspace.library` logic in
  `lsp/lua_ls.lua` and completes APIs for plugins on the rtp.

> Resolved (2026-11-23): folke/lazydev.nvim is installed and set up in
> `lua/plugins/languages.lua`, and the `on_init` block in `lsp/lua_ls.lua`
> that built `workspace.library` by hand is deleted. As before, a project with
> its own `.luarc.json` is left to its own settings. Compared in
> `lua/plugins/navigation.lua` under the old config and the new: the `vim` API
> resolves in both and there are no diagnostics in either, but hovering
> `require('oil').setup`, `telescope.load_extension` and
> `require('aerial').setup` went from `unknown` to the real signature and
> docs.

---

*Archived: 2026-11-23 (change zppmrtky)*

# [x] Choose between the two Claude integrations

`lua/plugins/terminals.lua` has two ways to run Claude Code: a plain
toggleterm terminal on `<leader>ac` / `<C-,>` (with `<leader>t` to send a
selection), and claudecode.nvim on `<leader>aC` with its own resume, add-file,
send and diff-accept keys. Decide which is primary and remove or demote the
other.

> Resolved (2026-11-23): decided in favour of the plain toggleterm terminal.
> claudecode.nvim is removed (32 plugins), along with its setup call and its
> eight `<leader>a` keymaps (`aC`, `ar`, `ab`, `as`, `am`, `aa`, `ad`). The
> agent terminals, `<C-,>` and `<leader>t` are untouched.

---

*Archived: 2026-11-23 (change kmxqsknw)*

# [x] Add obsidian.nvim for the notes vault

From the "Plugins to try" list:

- obsidian-nvim/obsidian.nvim: vault notes in Neovim, if the Telekasten
  leftover means that's still wanted.

> Resolved (2026-11-23): obsidian-nvim/obsidian.nvim is installed (33 plugins)
> and set up in `lua/plugins/tools.lua` for the `~/Work/Notes` vault only, and
> only if that directory exists. It is configured not to touch notes or the
> display: frontmatter management off, the concealing UI off (render-
> markdown's toggle covers it), the footer off, and new notes named after
> their title as the vault already does. Keys: `<Leader>oo` open note,
> `<Leader>os` search, `<Leader>on` new note, `<Leader>ob` backlinks; inside a
> vault note the plugin also maps `<CR>` to follow a link or toggle a
> checkbox. Checked against a scratch vault: a note is recognised, saving an
> edited note adds no frontmatter, and a new note is created under its title.
> The other two vaults Obsidian knows about (a client vault and an iCloud one)
> were deliberately left out of the config.

---

*Archived: 2026-11-23 (change wlykqxzr)*

# [x] Replace treesj and nvim-surround with mini.splitjoin and mini.surround

From the "Plugins to try" list:

- mini.splitjoin and mini.surround: already installed in mini.nvim; could
  replace treesj (7ms of startup) and nvim-surround.

> Resolved (2026-11-23): nvim-surround and treesj are removed (32 plugins now)
> in favour of `mini.surround` and `mini.splitjoin`, both configured onto the
> old keys: `ys`/`ds`/`cs`, visual `S` and `yss` for surround, and
> `<Space>m`/`<Space>s`/`<Space>j` for split/join. Sixteen sample edits were
> run under the old and new setup. Surround results are identical apart from
> where the cursor is left after adding. Split/join matches treesj for braces
> (trailing comma on split, none on join, padded braces, no trailing comma in
> JSON) thanks to three hooks. Two differences remain: splitting function
> arguments in parentheses adds no trailing comma, and mini.splitjoin only
> understands brackets, so it will not split an `if` or a block as treesj did.
> Startup time is unchanged within noise.

---

*Archived: 2026-11-23 (change rxowtpsz)*

# [x] Make terminals.lua table-driven

`lua/plugins/terminals.lua` has five near-identical `Terminal:new` + keymap
blocks (Claude, Gemini, Codex, OpenCode, Claude-Fable). Collapse them into one
table of `{ key, cmd, name }` and a loop, roughly 60 lines down to 15. While
there, decide between the two Claude integrations: toggleterm on `<leader>ac`
/ `<C-,>` and claudecode.nvim on `<leader>aC`.

> Resolved (2026-11-23): the five agent terminals are now one `agents` table
> of `{ key, name, cmd, count }` and a loop; the file went from 150 lines to
> 119. The `<C-,>` and send-selection shortcuts go through a single
> `preferred_term`. Keymaps, descriptions, terminal numbers, display names and
> commands are identical before and after (compared by recording what each key
> toggles under the old and new file). The second half of this item, choosing
> between toggleterm's Claude and claudecode.nvim, was not done and is now its
> own TODO item.

---

*Archived: 2026-11-23 (change rqunmnly)*

# [x] Replace markdown-preview.nvim and nvim-asciidoc-preview with live-preview.nvim

markdown-preview.nvim has been unmaintained since 2024-07.
brianhuster/live-preview.nvim is pure Lua (no Node), and previews Markdown,
AsciiDoc, HTML and SVG, so it replaces both plugins and the `npm install`
build hook in `pack.lua`.

> Resolved (2026-11-23): both plugins are removed and brianhuster/live-
> preview.nvim installed (34 plugins now). It needs no setup call and no build
> step, so the `npm install` branch of the `PackChanged` hook is gone too. Use
> `:LivePreview start` in a Markdown, AsciiDoc, HTML or SVG buffer, and
> `:LivePreview close` to stop. Checked headlessly for both a `.md` and an
> `.adoc` file: the server starts and returns a rendered HTML page to a
> browser-style request. Not looked at in an actual browser.

---

*Archived: 2026-11-23 (change moksqpwt)*

# [x] Point mini.nvim at its new home

The repo moved from `echasnovski/mini.nvim` to `nvim-mini/mini.nvim`; the URL
in `pack.lua` only works by redirect. Changing `src` may need a
`vim.pack.del` and re-add.

> Resolved (2026-11-23): `pack.lua` and `nvim-pack-lock.json` now name `nvim-
> mini/mini.nvim`. Changing the URL in `pack.lua` alone was not enough:
> vim.pack accepted it but left the lock file and the checkout's git remote on
> the old URL. So the lock entry's `src` was edited by hand and the plugin
> reinstalled from the lock file, which keeps it at the same revision
> (3923662b) with the new remote.

---

*Archived: 2026-11-23 (change monykulo)*

# [x] Replace diffview.nvim with codediff.nvim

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

> Resolved (2026-11-23): unblocked by fast-forwarding the neogit checkout to
> upstream master (323 commits, to 17929b7b of 2026-11-17) after discarding
> its one staged local change; the fork had no commits of its own.
> diffview.nvim is removed and esmuellert/codediff.nvim installed, with its
> diff library downloaded via `:CodeDiff install`. Neogit auto-detects
> codediff as its diff viewer, and `:CodeDiff HEAD~1 HEAD` opens the explorer
> and both sides without error. The updated neogit master is local only; it
> has not been pushed to the fork.

---

*Archived: 2026-11-23 (change kkzowpot)*

# [x] Replace edit-code-block.nvim with otter.nvim

edit-code-block.nvim is stale (2023, 30 stars). jmbuhr/otter.nvim gives LSP
features inside embedded code blocks in place, rather than editing in a split.

> Resolved (2026-11-23): edit-code-block.nvim is removed and jmbuhr/otter.nvim
> installed. Otter needs no setup call; it is activated per buffer with
> `:OtterActivate`, mapped to `<Leader>ro`. Activation is on demand rather
> than automatic because it starts a language server for each embedded
> language. Checked in a markdown file with a Lua block: otter detects the
> language, lua_ls attaches to the hidden otter buffer, and hover from inside
> the block returns lua_ls's answer. Diagnostics for an undefined global in
> the block did not appear in a headless test, so that part is unconfirmed.
> Note this is a change of model, not a like-for-like swap: `:EditCodeBlock`
> (open the block in a split) is gone.

---

*Archived: 2026-11-23 (change nonsrkrm)*

# [x] Replace molokai with a maintained Lua colorscheme

tomasr/molokai is vimscript, last touched 2022, and has no treesitter or LSP
highlight groups, which is why `apply_highlights()` in `init.lua` exists.
Candidate: loctvl842/monokai-pro.nvim. Should let most of
`apply_highlights()` go.

> Resolved (2026-11-23): molokai is removed and loctvl842/monokai-pro.nvim
> installed, loaded as `monokai-pro-classic` (the original Monokai palette,
> the closest filter to molokai). `apply_highlights()` is down to one line:
> `Comment` linked to `String`, a deliberate preference rather than a patch.
> The other seven overrides are gone: the theme defines `IncSearch`, the
> markdown heading groups and the markdown strong/italic groups itself,
> `@org.keyword.todo` had no org parser behind it, and `htmlComment` already
> links to `Comment` by default. Visible differences from molokai: the
> background is #272822 rather than #1b1d1e, markdown h1 and h2 are both
> yellow where they were orange and green, bold and italic markdown are no
> longer pink, and the theme sets the terminal palette, so embedded terminals
> pick up Monokai colours.

---

*Archived: 2026-11-23 (change opzuvsvu)*

# [x] Replace dirbuf.nvim with oil.nvim

dirbuf.nvim has had no commits since 2022-10. oil.nvim (stevearc, as with
conform and aerial) is the same edit-a-directory-as-a-buffer model and takes
the same `-` mapping. This also covers what nvim-tree was for.

> Resolved (2026-11-23): dirbuf.nvim is removed and oil.nvim installed in its
> place, with `-` mapped to `:Oil` and `show_hidden = true` to match dirbuf's
> default. Checked: `-` from a file opens its directory and `-` again goes up,
> `:edit` on a directory (as `<Leader>gp` does) opens in oil, hidden files are
> listed, and renaming a file by editing the buffer and saving works.

---

*Archived: 2026-11-23 (change ppnsynrk)*

# [x] Guard dev-plugin loading against missing directories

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

> Resolved (2026-11-23): `pack.lua` now lists the checkouts in a `dev_plugins`
> table (all using `~`) and prepends only those that exist. A new
> `utils.with_plugin(name, configure)` runs a plugin's setup and keymaps only
> if its module is on the runtimepath; neogit, oversight, neojj, spacetime and
> gh-board all go through it. It checks with `vim.loader.find` rather than
> `pcall(require, …)`, so an error inside a plugin that is present still
> surfaces, which matters for plugins under development. Missing checkouts are
> skipped silently. Verified on a scratch copy with the paths pointed at a
> non-existent directory: clean startup, no dev plugins loaded, the rest of
> the config intact.

---

*Archived: 2026-11-23 (change rvopyvxt)*

# [x] Remove orphaned, unused and dead plugins and files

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

> Resolved (2026-11-23): all six bullets done. blink.cmp, friendly-snippets,
> stylua-nvim and nvim-tree.lua are removed with `vim.pack.del`, leaving 35
> plugins declared, installed and locked, none inactive. `lua/palette.lua`,
> `ftplugin/telekasten.lua` and the whole `ftdetect/` directory are deleted,
> along with the `mojo` line in `filetype.lua`; `.ino`, `.svelte` and `.mojo`
> are still detected by the runtime.

---

*Archived: 2026-11-23 (change mmqonvxm)*

# [x] Isolate the private vim._core.ui2 API usage

`init.lua` calls `require('vim._core.ui2').enable({})` — a private, unstable
Neovim module (the `_core` namespace carries no compatibility guarantee, and
this is the experimental message-UI). It works on 0.12.5 today but is likely
to break on upgrade. Wrap it in `pcall` with a `vim.notify` fallback so a
future nightly/stable bump degrades gracefully instead of aborting init, and
add a short comment noting it's experimental and where it came from.

> Resolved (2026-11-23): the call is wrapped in `pcall`; on failure init
> carries on with the classic message UI and a scheduled `vim.notify` warning
> reports the error. A comment points at `:help ui2` and says why the guard is
> there. Checked by simulating both a missing module and an `enable()` that
> throws: the rest of init (colorscheme, plugins, keymaps) still loads and the
> warning appears.

---

*Archived: 2026-11-23 (change uuuzvnso)*

# [x] Bring CLAUDE.md and docs/plugin-review.md up to date

`CLAUDE.md` still describes blink.cmp (completion is native 0.12 now),
mini.files and mini.statusline (neither is set up), and says `<Leader>v`
executes dev code (it restarts Neovim). `docs/plugin-review.md` (2026-01-25)
describes lazy.nvim specs and a `personal.lua` that no longer exists in that
form; delete it or regenerate it.

> Resolved (2026-11-23): rewrote `CLAUDE.md` against the config as it stands
> (native completion and folding, the real `plugin/` and `lsp/` contents,
> current keymap prefixes, all six development plugins, and the TODO archiving
> convention). Deleted `docs/plugin-review.md` rather than regenerating it:
> every recommendation in it had either been done or been overtaken.

---

*Archived: 2026-11-23 (change mqnxznlr)*

# [x] Drop conform formatter overrides that duplicate built-ins

Most of the `formatters = {}` block in `lua/plugins/editing.lua` re-declares
formatters conform already ships: mdformat, jq, erlfmt, gleam, yamlfmt, plus
`purs-tidy`, `nixpkgs_fmt`, `zigfmt` and `mojo_format` under their built-in
names. Point `formatters_by_ft` at the built-in names and delete the
overrides. Only `dhall` has no built-in and needs to stay.

> Resolved (2026-11-23): deleted the mdformat, erlfmt, gleam, yamlfmt,
> purs_tidy, mojofmt and zig overrides, with `formatters_by_ft` now naming the
> built-ins `purs-tidy`, `mojo_format` and `zigfmt`. The `jq` override stays:
> it turned out not to be a duplicate, since the built-in indents by
> 'shiftwidth' (4) where ours keeps jq's 2 spaces. `dhall` stays, and `purty`
> is left for the PureScript item. Markdown, JSON and YAML format byte-for-
> byte the same before and after; the erlang, gleam, mojo, zig and purescript
> formatters weren't installed here, so those were compared by reading the
> built-in definitions.

---

*Archived: 2026-11-23 (change xpkvzpmx)*

# [x] Fix the treesitter parser list

The `parsers` list in `lua/plugins/languages.lua` has drifted: `rust.so` is
installed but not listed, and there are no parsers for nix, python, json,
yaml, bash or zig, so those filetypes (Nix especially) fall back to regex
syntax. Add them.

> Resolved (2026-11-23): added bash, json, nix, python, rust, yaml and zig to
> the list (now alphabetical) and installed them; treesitter highlighting
> starts for all seven filetypes.

---

*Archived: 2026-11-23 (change tooqnkuo)*

# [x] Replace nvim-ufo with native folding

Core now does what ufo is configured for here:
`foldmethod=expr`, `foldexpr=v:lua.vim.treesitter.foldexpr()` (or
`vim.lsp.foldexpr()`), `foldtext=''`. Drops nvim-ufo and promise-async.

> Resolved (2026-11-23): removed nvim-ufo and promise-async (`vim.pack.del`,
> so the lockfile shrinks too). The global default is now `foldmethod=indent`
> with `foldtext=''`; `lua/plugins/languages.lua` switches a window to
> `vim.treesitter.foldexpr()` when its buffer has a running parser and a folds
> query. `ftplugin/purescript.lua` still wins with its own indent folding.

---

*Archived: 2026-11-23 (change qzpzoxrm)*

# [x] Move off archived external tools

- nixpkgs-fmt is archived upstream; switch to `nixfmt` (built into conform).
  Affects `lua/plugins/editing.lua` and `formatprg` in `ftplugin/nix.lua`.
- erlang_ls is archived; its successor is ELP (erlang-language-platform).
  Affects `lsp/erlangls.lua`.

> Resolved (2026-11-23): conform now runs `nixfmt` for Nix, falling back to
> `nixpkgs_fmt` when nixfmt isn't on the PATH, and `ftplugin/nix.lua` picks
> `formatprg` the same way. `lsp/erlangls.lua` is replaced by `lsp/elp.lua`
> (`elp server`). Neither nixfmt nor elp was installed on this machine at the
> time, so only the fallback path was exercised.

---

*Archived: 2026-11-23 (change qzlzylxw)*

# [x] Delete the redundant rtp/package.path loop in pack.lua

`lua/config/pack.lua` follows `vim.pack.add(plugins)` with a loop that
re-prepends every plugin's directory to the runtimepath and splices its `lua/`
dir into `package.path`. `vim.pack.add()` already does this. Verified
2026-11-23 on a scratch copy of the config with the loop removed: startup had
no errors and `:Telescope`, `:Neogit`, `:Gitsigns`, `:AerialToggle`, `:DB`,
`:Dirbuf` and the molokai colorscheme were all present. Just delete it.

> Resolved (2026-11-23): deleted the loop. A snapshot of the runtimepath
> entries, user commands and normal-mode keymaps taken before and after is
> identical (404 lines each), and startup reports no errors.

---

*Archived: 2026-11-23 (change zrmmytrs)*

# [x] Remove the redundant ftplugin commentstring lines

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

> Resolved (2026-11-23): deleted the seven redundant lines, which removed
> `ftplugin/{kdl,rescript,sql,toml}.lua` outright. dhall, ledger and toit now
> set `vim.bo.commentstring`, and `ftplugin/nix.lua` sets `vim.bo.formatprg`
> for the same reason. `mini.test` is set up once in
> `lua/plugins/interface.lua`.

---

*Archived: 2026-11-23 (change nqwurspx)*

# [x] Fix the dead `<Leader>u` undotree mapping

`init.lua` maps `<Leader>u` to `:Undotree`, but that command doesn't exist at
startup: 0.12 ships it as the opt-in `nvim.undotree` plugin under
`$VIMRUNTIME/pack/dist/opt`.

> Resolved (2026-11-23): added `vim.cmd.packadd('nvim.undotree')` before the
> mapping; `:Undotree` now exists at startup.

---

*Archived: 2026-11-23 (change nqwurspx)*

# [x] Make the Haskell and Lua `<Leader>d…` keymaps buffer-local

`ftplugin/haskell.lua` (`<Leader>dg`, `<Leader>dt`) and `ftplugin/lua.lua`
(`<Leader>dt`) set their keymaps globally, so whichever filetype was opened
last owned `<Leader>dt` in every buffer, and the Haskell `t`-mode maps made
every terminal hesitate on a comma.

> Resolved (2026-11-23): the ftplugin maps are now `buffer = true` and
> normal-mode only. The ghcid and cabal-test terminals map their own toggle
> key on their own buffer in `on_open` (`lua/haskell.lua`), so they can still
> be toggled shut from inside.

---

*Archived: 2026-11-23 (change nqwurspx)*

# [x] Stop pinning rustfmt to edition 2021

`lua/plugins/editing.lua` overrode conform's `rustfmt` with
`args = { '--edition', '2021' }`. The built-in reads the edition from
`Cargo.toml`, so the override formatted 2024-edition crates as 2021.

> Resolved (2026-11-23): deleted the override; conform's built-in is used.

---

*Archived: 2026-11-23 (change nqwurspx)*

# [x] Resolve the `<Leader>w` prefix collision

`<Leader>w` is jump-to-char (mini.jump2d), but `plugin/lsp.lua` mapped
`<Leader>wa/wr/wl` in every LSP buffer, so the jump had to wait out
`timeoutlen`.

> Resolved (2026-11-23): the workspace-folder maps moved to `<Leader>Wa`,
> `<Leader>Wr` and `<Leader>Wl`.

---

*Archived: 2026-11-23 (change nqwurspx)*

# [x] Build nvim-asciidoc-preview's server

The plugin's `server/` had no `node_modules`: the `PackChanged` hook in
`lua/config/pack.lua` only built telescope-fzf-native, and vim.pack runs no
build steps of its own.

> Resolved (2026-11-23): the hook now runs
> `npm install --omit=dev --no-save` in `server/` on install and update. Ran
> it once by hand for the existing checkout; the server starts and answers
> HTTP 200.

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
