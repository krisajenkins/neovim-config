------------------------------------------------------------
-- Core key mappings and options.
------------------------------------------------------------
vim.keymap.set('i', 'jk', '<esc>', { noremap = true })
vim.g.mapleader = ','
vim.g.maplocalleader = ','
-- 'internal' matters: without it Neovim shells out to diff(1), which ignores
-- 'algorithm'.
vim.opt.diffopt = 'internal,iwhite,filler,context:20,algorithm:histogram,inline:word'
vim.opt.pumborder = 'single'
vim.opt.winborder = 'rounded'
vim.opt.exrc = true
vim.opt.signcolumn = 'yes'
vim.opt.wrap = true
vim.opt.number = false
vim.opt.ruler = true
vim.opt.showbreak = '↪'
vim.opt.linebreak = true
vim.opt.tabstop = 4
vim.opt.smarttab = true
vim.opt.smartindent = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.termguicolors = true
vim.opt.mouse = 'a'
vim.opt.conceallevel = 0
vim.opt.grepprg = 'rg --vimgrep --smart-case'
vim.opt.grepformat = '%f:%l:%c:%m'

vim.opt.breakindent = true
vim.opt.hlsearch = true
vim.opt.inccommand = 'split'
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.undofile = true
vim.opt.timeoutlen = 300
vim.opt.updatetime = 250

------------------------------------------------------------
-- Plugins (vim.pack)
------------------------------------------------------------
require('config.pack')

------------------------------------------------------------
-- Extra Config.
------------------------------------------------------------

-- The redesigned messages/cmdline UI (:help ui2). 0.12 ships it as
-- experimental and only reachable through a private module, so the path or
-- the API may change in any release. Don't let that take the rest of init
-- down with it: fall back to the classic UI and say so.
local ui2_ok, ui2_err = pcall(function()
    require('vim._core.ui2').enable({})
end)
if not ui2_ok then
    vim.schedule(function()
        vim.notify(
            'ui2 could not be enabled; using the classic message UI.\n' .. ui2_err,
            vim.log.levels.WARN
        )
    end)
end

-- Colorscheme: Monokai Pro's "classic" filter, the original Monokai palette,
-- but on molokai's neutrals. Classic Monokai's background and greys are a warm
-- olive-brown; molokai's are a cool near-black, which is the look wanted here.
-- Only the neutrals are replaced: the accent colours are already the same.
require('monokai-pro').setup({
    filter = 'classic',
    override_palette = function()
        return {
            dark2 = '#0d0e0f',
            dark1 = '#141617',
            background = '#1b1d1e', -- molokai Normal background
            text = '#f8f8f2', -- molokai Normal foreground
            accent1 = '#f92672',
            accent2 = '#fd971f',
            accent3 = '#e6db74',
            accent4 = '#a6e22e',
            accent5 = '#66d9ef',
            accent6 = '#ae81ff',
            dimmed1 = '#c0c1b5',
            dimmed2 = '#919288',
            dimmed3 = '#7e8e91', -- molokai Comment
            dimmed4 = '#465457', -- molokai LineNr
            dimmed5 = '#293739', -- molokai CursorLine
        }
    end,
})
vim.cmd('colorscheme monokai-pro-classic')

-- Diagnostics are now handled by LSP plugin mappings
vim.keymap.set('n', '<Leader>m', ':write<CR>:make<CR>', { desc = '[M]ake' })
-- :Undotree ships with 0.12 as an opt-in plugin; it has to be packadd-ed.
vim.cmd.packadd('nvim.undotree')
vim.keymap.set('n', '<Leader>u', ':Undotree<CR>', { desc = '[U]ndo tree' })

-- Highlight customisation.
-- Re-applied on every ColorScheme load so a :colorscheme change doesn't wipe
-- it, and applied once now so it takes effect immediately.
local function apply_highlights()
    -- Comments are for reading: give them the string colour, not a dim grey.
    vim.api.nvim_set_hl(0, 'Comment', { link = 'String' })
end

vim.api.nvim_create_autocmd('ColorScheme', {
    desc = 'Re-apply highlight customisations after a colorscheme change',
    callback = apply_highlights,
})

apply_highlights()

-- Show user-placed marks in the signcolumn (Neovim 0.12 MarkSet event)
vim.api.nvim_create_autocmd('MarkSet', {
    desc = 'Display marks in the signcolumn',
    callback = function(ev)
        local mark = ev.data and ev.data.mark
        if not mark or not mark:match('^[a-zA-Z]$') then
            return
        end
        local pos = vim.api.nvim_buf_get_mark(ev.buf, mark)
        if pos[1] == 0 then
            return
        end
        local name = 'UserMark_' .. mark
        vim.fn.sign_define(name, { text = mark, texthl = 'Identifier' })
        vim.fn.sign_unplace('UserMarks', { buffer = ev.buf, id = mark:byte() })
        vim.fn.sign_place(mark:byte(), 'UserMarks', name, ev.buf, { lnum = pos[1], priority = 10 })
    end,
})

vim.api.nvim_create_autocmd('QuickFixCmdPost', {
    desc = 'Open quickfix window if there are results.',
    pattern = '[^l]*',
    callback = function()
        vim.cmd.cwindow()
    end,
})

vim.keymap.set('n', '<leader>v', function()
    vim.cmd(':wall')
    vim.cmd(':mksession! /tmp/nvim-restart.vim')
    vim.cmd(':restart -S /tmp/nvim-restart.vim')
end, { desc = "Run the thing you're de[V]eloping" })
