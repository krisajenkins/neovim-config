vim.keymap.set('n', '<Leader>dt', function()
    require('mini.test').run()
end, { desc = '[D]ev mini[T]est run', buffer = true })
