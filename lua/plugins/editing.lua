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
        mojo = { 'mojofmt' },
        kotlin = { 'ktfmt' },
        kdl = { 'kdlfmt' },
        -- nixpkgs-fmt is archived upstream in favour of nixfmt. Prefer nixfmt,
        -- falling back for environments that only provide the old one.
        nix = { 'nixfmt', 'nixpkgs_fmt', stop_after_first = true },
        purescript = { 'purs_tidy' },
        python = { 'ruff_organize_imports', 'ruff_format' },
        rescript = { 'rescript-format' },
        rust = { 'rustfmt' },
        typescript = { 'prettier' },
        typescriptreact = { 'prettier' },
        toml = { 'taplo' },
        yaml = { 'yamlfmt' },
        zig = { 'zig' },
    },
    formatters = {
        purty = {
            command = 'purty',
            args = { '-' },
        },
        purs_tidy = {
            command = 'purs-tidy',
            args = { 'format' },
        },
        mdformat = {
            command = 'mdformat',
            args = { '-' },
        },
        jq = {
            command = 'jq',
            args = { '.' },
        },
        erlfmt = {
            command = 'erlfmt',
            args = { '-' },
        },
        gleam = {
            command = 'gleam',
            args = { 'format', '--stdin' },
        },
        yamlfmt = {
            command = 'yamlfmt',
            args = { '-' },
        },
        dhall = {
            command = 'dhall',
            args = { 'format' },
        },
        mojofmt = {
            command = 'mojo',
            args = { 'format', '-' },
        },
        zig = {
            command = 'zig',
            args = { 'fmt', '--stdin' },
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
