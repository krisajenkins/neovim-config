-- Shared, single-instance toggleterm terminals for Haskell development.
-- Defined at module scope so require()'s cache keeps them unique even when
-- ftplugin/haskell.lua re-runs for every buffer.

local Terminal = require('toggleterm.terminal').Terminal

local M = {}

M.keys = {
    ghcid = '<Leader>dg',
    test = '<Leader>dt',
}

-- The toggle keys are buffer-local to Haskell buffers (ftplugin/haskell.lua),
-- so each terminal also maps its own key on its own buffer; otherwise there
-- would be no way to toggle it shut from inside.
local function map_toggle(term, keys, desc)
    vim.keymap.set({ 'n', 't' }, keys, function()
        term:toggle()
    end, { desc = desc, buffer = term.bufnr })
end

local function size()
    return math.floor(vim.o.lines * 0.2)
end

M.ghcid = Terminal:new({
    cmd = 'ghcid',
    count = 10,
    display_name = ' ghcid ',
    direction = 'horizontal',
    size = size,
    close_on_exit = false,
    hidden = true,
    auto_scroll = true,
    on_open = function(term)
        map_toggle(term, M.keys.ghcid, '[D]ev [G]hcid toggle')
        vim.cmd('wincmd p')
    end,
})

M.test = Terminal:new({
    cmd = 'cabal test --test-show-details=direct',
    count = 11,
    display_name = ' cabal test ',
    direction = 'horizontal',
    size = size,
    close_on_exit = false,
    hidden = true,
    on_open = function(term)
        map_toggle(term, M.keys.test, '[D]ev cabal [T]est')
    end,
})

return M
