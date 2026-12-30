-- Neogit (dev plugin)
require('utils').with_plugin('neogit', function(neogit)
    neogit.setup({})
    vim.keymap.set(
        'n',
        '<Leader>gs',
        ':Neogit cwd=%:p:h<CR>',
        { desc = 'Git [S]tatus', noremap = true }
    )
end)

-- Gitsigns
require('gitsigns').setup({
    signs = {
        add = { text = '+' },
        change = { text = '│' },
        delete = { text = '-' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
        untracked = { text = '?' },
    },
})

-- DAP (Debug Adapter Protocol). Set up on first use: it's slow to load and
-- most sessions never debug anything.
local load_dap = require('utils').lazy_setup('plugin/dap.lua', '^Dap', function()
    local dap = require('dap')
    dap.adapters.python = {
        type = 'executable',
        command = 'python',
        args = { '-m', 'debugpy.adapter' },
    }
    dap.configurations.python = {
        {
            type = 'python',
            name = 'Launch File',
            request = 'launch',
            program = '${file}',
        },
    }
    require('dapui').setup()
    require('nvim-dap-virtual-text').setup({})
end)

local function map_dap(keys, desc, fn)
    vim.keymap.set('n', '<Leader>' .. keys, function()
        load_dap()
        fn()
    end, { desc = desc })
end

-- stylua: ignore start
map_dap('db', '[D]ebug [B]reakpoint', function() require('dap').toggle_breakpoint() end)
map_dap('dr', '[D]ebug [R]epl', function() require('dap').repl.toggle() end)
map_dap('dc', '[D]ebug [C]ontinue', function() require('dap').continue() end)
map_dap('do', '[D]ebug step [O]ver', function() require('dap').step_over() end)
map_dap('du', '[D]ebug step o[U]t', function() require('dap').step_out() end)
map_dap('di', '[D]ebug step [I]nto', function() require('dap').step_into() end)
map_dap('dp', '[D]ebug [P]anels', function() require('dapui').toggle() end)
map_dap('dh', '[D]ebug [H]over scopes', function() require('dapui').float_element('scopes') end)
-- stylua: ignore end

-- Executor
local executor = require('executor')
executor.setup({ use_split = false })
vim.keymap.set('n', '<leader>xr', executor.commands.run, { desc = 'e[X]ecutor [R]un' })
vim.keymap.set('n', '<leader>xv', executor.commands.toggle_detail, { desc = 'e[X]ecutor [V]iew' })

-- Checkmate (TODO.md formatting)
require('checkmate').setup({
    files = {
        'todo',
        'TODO',
        'todo.md',
        'TODO.md',
        'TODO*.md',
    },
})

-- CSV viewer
require('csvview').setup({
    view = {
        display_mode = 'border',
    },
    keymaps = {
        jump_next_field_end = { '<Tab>', mode = { 'n', 'v' } },
        jump_prev_field_end = { '<S-Tab>', mode = { 'n', 'v' } },
        textobject_field_inner = { 'if', mode = { 'o', 'x' } },
        textobject_field_outer = { 'af', mode = { 'o', 'x' } },
    },
})

-- Obsidian: work with the notes vault from Neovim (links, backlinks, search,
-- new notes). Only set up where the vault exists, and only once a note is
-- opened or an :Obsidian command is run (the keymaps below all run one).
local obsidian_vault = vim.fn.expand('~/Work/Notes')
if vim.fn.isdirectory(obsidian_vault) == 1 then
    local load_obsidian = require('utils').lazy_setup(
        'plugin/obsidian.lua',
        '^Obsidian$',
        function()
            require('obsidian').setup({
                legacy_commands = false,
                workspaces = {
                    { name = 'notes', path = obsidian_vault },
                },
                -- Name new notes after their title, as the vault already does
                -- ("Some Title.md"), rather than the default timestamp id.
                note_id_func = function(title)
                    title = title and vim.trim(title) or ''
                    if title == '' then
                        return require('obsidian.builtin').zettel_id()
                    end
                    return (title:gsub('[/\\:]', '-'))
                end,
                -- Leave notes as written: don't add or rewrite frontmatter on save.
                frontmatter = { enabled = false },
                -- The concealing UI needs 'conceallevel' 1-2 (it's 0 here), and
                -- render-markdown's <Leader>rm toggle already covers it.
                ui = { enable = false },
                footer = { enabled = false },
            })
        end
    )

    -- BufReadPre, not FileType: setup registers its own FileType autocmd, which
    -- has to exist before this buffer's filetype is detected.
    vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile' }, {
        desc = 'Set up obsidian.nvim on opening a note from the vault',
        pattern = obsidian_vault .. '/*.md',
        once = true,
        callback = load_obsidian,
    })

    vim.keymap.set(
        'n',
        '<Leader>oo',
        '<Cmd>Obsidian quick_switch<CR>',
        { desc = '[O]bsidian [O]pen note' }
    )
    vim.keymap.set('n', '<Leader>os', '<Cmd>Obsidian search<CR>', { desc = '[O]bsidian [S]earch' })
    vim.keymap.set('n', '<Leader>on', '<Cmd>Obsidian new<CR>', { desc = '[O]bsidian [N]ew note' })
    vim.keymap.set(
        'n',
        '<Leader>ob',
        '<Cmd>Obsidian backlinks<CR>',
        { desc = '[O]bsidian [B]acklinks' }
    )
end
