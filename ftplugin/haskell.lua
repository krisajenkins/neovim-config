vim.opt_local.makeprg = 'cabal build'
vim.opt_local.commentstring = '-- %s'

local hs = require('haskell')

-- Buffer-local: these only make sense in Haskell buffers (and in the
-- terminals themselves, which map the same keys in lua/haskell.lua).
vim.keymap.set('n', hs.keys.ghcid, function()
    hs.ghcid:toggle()
end, { desc = '[D]ev [G]hcid toggle', buffer = true })

vim.keymap.set('n', hs.keys.test, function()
    hs.test:toggle()
end, { desc = '[D]ev cabal [T]est', buffer = true })
