-- Code formatter
local conform = require('conform')
conform.setup({
    formatters_by_ft = {
        arduino = { 'clang-format' },
        c = { 'clang-format' },
        cpp = { 'clang-format' },
        css = { 'prettier' },
        dhall = { 'dhall' },
        erlang = { 'erlfmt' },
        gleam = { 'gleam' },
        elm = { 'elm_format' },
        html = { 'prettier' },
        haskell = { 'fourmolu' },
        javascript = { 'prettier' },
        json = { 'jq' },
        jsonl = { 'jq_lines' },
        lua = { 'stylua' },
        -- Not mdformat: without plugins it mangles frontmatter and [[a|b]] links.
        markdown = { 'prettier' },
        mojo = { 'mojo_format' },
        kotlin = { 'ktfmt' },
        kdl = { 'kdlfmt' },
        nix = { 'nixfmt' },
        purescript = { 'purs-tidy' },
        python = { 'ruff_organize_imports', 'ruff_format' },
        rescript = { 'rescript-format' },
        rust = { 'rustfmt' },
        typescript = { 'prettier' },
        typescriptreact = { 'prettier' },
        toml = { 'taplo' },
        yaml = { 'yamlfmt' },
        zig = { 'zigfmt' },
    },
    -- Only formatters conform doesn't ship, or ships with different behaviour.
    formatters = {
        purty = {
            command = 'purty',
            args = { '-' },
        },
        -- Not a duplicate of the built-in, which passes --indent 'shiftwidth'
        -- (4 here); this keeps jq's own 2-space default.
        jq = {
            command = 'jq',
            args = { '.' },
        },
        -- JSON Lines: one record per line, so the output must stay compact.
        jq_lines = {
            command = 'jq',
            args = { '-c', '.' },
        },
        dhall = {
            command = 'dhall',
            args = { 'format' },
        },
    },
})

vim.keymap.set('n', 'Œ', conform.format, { desc = 'Reformat buffer' })

-- Surround, on the vim-surround keys (ys, ds, cs, S in visual mode, yss)
-- rather than mini.surround's own sa/sd/sr. See
-- :help MiniSurround-vim-surround-config.
require('mini.surround').setup({
    mappings = {
        add = 'ys',
        delete = 'ds',
        replace = 'cs',
        find = '',
        find_left = '',
        highlight = '',
        suffix_last = '',
        suffix_next = '',
    },
    search_method = 'cover_or_next',
})
vim.keymap.del('x', 'ys')
vim.keymap.set(
    'x',
    'S',
    [[:<C-u>lua MiniSurround.add('visual')<CR>]],
    { silent = true, desc = 'Add surrounding to selection' }
)
vim.keymap.set('n', 'yss', 'ys_', { remap = true, desc = 'Add surrounding to line' })

-- Split/join of bracketed lists (arguments, tables, arrays), on the keys
-- treesj used. Unlike treesj this knows brackets, not syntax: it won't
-- split an `if` or a block.
local splitjoin = require('mini.splitjoin')

-- Keep `{ ... }` tidy the way treesj did: a trailing comma when split, none
-- when joined, and padding inside the braces on one line. JSON is left out
-- of the trailing comma, where it would be a syntax error.
local curly = { brackets = { '%b{}' } }
local add_trailing_comma = splitjoin.gen_hook.add_trailing_separator(curly)
local function add_trailing_comma_unless_json(positions)
    if vim.bo.filetype == 'json' then
        return positions
    end
    return add_trailing_comma(positions)
end

splitjoin.setup({
    mappings = {
        toggle = '<Space>m',
        split = '<Space>s',
        join = '<Space>j',
    },
    split = { hooks_post = { add_trailing_comma_unless_json } },
    join = {
        hooks_post = {
            splitjoin.gen_hook.del_trailing_separator(curly),
            splitjoin.gen_hook.pad_brackets(curly),
        },
    },
})
