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

-- DAP (Debug Adapter Protocol)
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
vim.keymap.set('n', '<Leader>db', dap.toggle_breakpoint, { desc = '[D]ebug [B]reakpoint' })
vim.keymap.set('n', '<Leader>dr', dap.repl.toggle, { desc = '[D]ebug [R]epl' })
vim.keymap.set('n', '<Leader>dc', dap.continue, { desc = '[D]ebug [C]ontinue' })
vim.keymap.set('n', '<Leader>do', dap.step_over, { desc = '[D]ebug step [O]ver' })
vim.keymap.set('n', '<Leader>du', dap.step_out, { desc = '[D]ebug step o[U]t' })
vim.keymap.set('n', '<Leader>di', dap.step_into, { desc = '[D]ebug step [I]nto' })

-- DAP UI
local dapui = require('dapui')
dapui.setup()
vim.keymap.set('n', '<Leader>dp', dapui.toggle, { desc = '[D]ebug [P]anels' })
vim.keymap.set('n', '<Leader>dh', function()
    dapui.float_element('scopes')
end, { desc = '[D]ebug [H]over scopes' })

-- DAP Virtual Text
require('nvim-dap-virtual-text').setup({})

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
-- new notes). Only set up where the vault exists.
local obsidian_vault = vim.fn.expand('~/Work/Notes')
if vim.fn.isdirectory(obsidian_vault) == 1 then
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
