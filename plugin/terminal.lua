vim.keymap.set('n', '<leader>tt', ':edit term://zsh<CR>', { desc = 'Open a [T]erminal' })

vim.api.nvim_create_autocmd('TermOpen', {
    callback = function(ev)
        local opts = { buffer = ev.buf }
        vim.keymap.set('t', 'jk', [[<C-\><C-n>]], opts)

        -- Window keymaps only make sense for split terminals. In a floating
        -- terminal (e.g. toggleterm), wincmd would move focus out of the float
        -- and close it, and <C-w> would shadow the shell's delete-word. Leave
        -- these to pass through to the shell (e.g. <C-l> clears the screen,
        -- <C-w> deletes the previous word).
        if vim.api.nvim_win_get_config(0).relative == '' then
            vim.keymap.set('t', '<C-h>', [[<Cmd>wincmd h<CR>]], opts)
            vim.keymap.set('t', '<C-l>', [[<Cmd>wincmd l<CR>]], opts)
            vim.keymap.set('t', '<C-w>', [[<C-\><C-n><C-w>]], opts)
        end

        -- Go into append mode straight away.
        vim.cmd('startinsert!')
    end,
})
