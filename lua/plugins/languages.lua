-- JSON Lines has no parser of its own; the JSON one accepts many top-level values.
vim.treesitter.language.register('json', 'jsonl')

-- Fold the current window by treesitter, if its buffer has a running parser
-- and the language ships a folds query. Otherwise leave the global default
-- (indent folds, see lua/plugins/interface.lua) alone.
local function use_treesitter_folds(buf)
    if vim.api.nvim_get_current_buf() ~= buf then
        return
    end
    local highlighter = vim.treesitter.highlighter.active[buf]
    if not highlighter then
        return
    end
    if not vim.treesitter.query.get(highlighter.tree:lang(), 'folds') then
        return
    end
    vim.wo[0][0].foldmethod = 'expr'
    vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
end

-- Enable treesitter highlighting for any buffer that has a parser available
vim.api.nvim_create_autocmd('FileType', {
    callback = function(ev)
        if pcall(vim.treesitter.start, ev.buf) then
            use_treesitter_folds(ev.buf)
        end
    end,
})

-- Fold options are per window, so a buffer that was loaded in the background
-- (or is shown in a second window) needs them set when it's displayed.
vim.api.nvim_create_autocmd('BufWinEnter', {
    callback = function(ev)
        use_treesitter_folds(ev.buf)
    end,
})

-- Treesitter parser installation (deferred to avoid slowing startup)
local parsers = {
    'bash',
    'gleam',
    'haskell',
    'html',
    'javascript',
    'json',
    'kdl',
    'lua',
    'markdown_inline',
    'nix',
    'purescript',
    'python',
    'rust',
    'sql',
    'svelte',
    'toml',
    'typescript',
    'unison',
    'vhs',
    'vim',
    'vimdoc',
    'yaml',
    'zig',
}

-- Register the Allium parser with the new nvim-treesitter API. nvim-allium
-- ships its own registration, but it targets the pre-rewrite API
-- (get_parser_configs/install_info.files), which the current nvim-treesitter
-- dropped, so we wire it up here instead. The installer reloads the parsers
-- module from disk on every run (firing User TSUpdate), so we must re-add our
-- entry on that event rather than mutating the table just once.
local function register_allium()
    require('nvim-treesitter.parsers').allium = {
        install_info = {
            url = 'https://github.com/juxt/tree-sitter-allium',
            branch = 'master',
        },
        tier = 3,
    }
end
register_allium()
vim.api.nvim_create_autocmd('User', {
    pattern = 'TSUpdate',
    callback = register_allium,
})
table.insert(parsers, 'allium')

vim.api.nvim_create_autocmd('VimEnter', {
    callback = function()
        local install = require('nvim-treesitter.install')
        for _, lang in ipairs(parsers) do
            -- install() is a no-op if the parser is already present and up to date
            install.install(lang)
        end
    end,
})

-- Lazydev: teaches lua_ls about Neovim. It supplies the runtime and `vim`
-- API types, and adds each plugin's types to the workspace only once a file
-- actually requires it, so lua_ls isn't indexing every plugin up front.
require('lazydev').setup({
    library = {
        -- vim.uv
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
    },
    integrations = {
        lspconfig = false,
        cmp = false,
    },
    -- A project with its own .luarc.json has made its own arrangements.
    enabled = function(root_dir)
        return not (
            vim.uv.fs_stat(root_dir .. '/.luarc.json')
            or vim.uv.fs_stat(root_dir .. '/.luarc.jsonc')
        )
    end,
})

-- Allium
local ok_allium, nvim_allium = pcall(require, 'nvim-allium')
if ok_allium then
    nvim_allium.setup({})
end

-- Render markdown (disabled by default, toggle with <Leader>rm)
require('render-markdown').setup({
    enabled = false,
    render_modes = { 'n', 'c' },
})

vim.keymap.set('n', '<Leader>rm', function()
    local rm = require('render-markdown')
    rm.toggle()
    local state = require('render-markdown.state')
    if state.enabled then
        vim.opt_local.conceallevel = 2
    else
        vim.opt_local.conceallevel = 0
    end
end, { desc = '[R]ender [M]arkdown toggle' })

-- Otter: LSP features (hover, go-to-definition, completion, diagnostics)
-- inside the code blocks of the current buffer. On demand rather than
-- automatic, since activating starts a language server for every language
-- the document embeds.
vim.keymap.set(
    'n',
    '<Leader>ro',
    '<Cmd>OtterActivate<CR>',
    { desc = '[R]un [O]tter (LSP in code blocks)' }
)

-- Crates: dependency versions and available upgrades inline in Cargo.toml. It
-- runs an in-process language server, so the usual LSP keys cover the rest: K
-- for crate/version/feature details, gra to upgrade, and native completion.
require('crates').setup({})

-- Toit IDE tools
vim.api.nvim_create_autocmd('FileType', {
    pattern = 'toit',
    callback = function()
        local ide_tools_path = vim.fn.stdpath('data') .. '/site/pack/core/opt/ide-tools/start/vim'
        if vim.fn.isdirectory(ide_tools_path) == 1 then
            vim.opt.rtp:append(ide_tools_path)
        end
    end,
})
