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
        lua = { 'stylua' },
        markdown = { 'mdformat' },
        mojo = { 'mojo_format' },
        kotlin = { 'ktfmt' },
        kdl = { 'kdlfmt' },
        -- nixpkgs-fmt is archived upstream in favour of nixfmt. Prefer nixfmt,
        -- falling back for environments that only provide the old one.
        nix = { 'nixfmt', 'nixpkgs_fmt', stop_after_first = true },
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
        dhall = {
            command = 'dhall',
            args = { 'format' },
        },
    },
})

vim.keymap.set('n', 'Œ', conform.format, { desc = 'Reformat buffer' })

-- Surround
require('nvim-surround').setup({})

-- Split/join
require('treesj').setup({})

-- Edit code blocks
require('ecb').setup({})
