-- neomd (https://github.com/ssp-data/neomd): a standalone TUI mail client,
-- not a Neovim plugin, so this just runs it in a floating toggleterm. The
-- binary comes from the nix-kris profile; its config is
-- ~/.config/neomd/config.toml.
--
-- Running it inside Neovim's terminal, rather than straight in the outer
-- terminal, also means escape sequences smuggled in an email body (neomd does
-- not strip them) hit libvterm, which ignores clipboard writes (OSC 52).
if vim.fn.executable('neomd') == 0 then
    return
end

local Terminal = require('toggleterm.terminal').Terminal

local neomd = Terminal:new({
    cmd = 'neomd',
    -- toggleterm's terminal number: unique, and clear of the agent terminals.
    count = 7,
    display_name = ' Mail ',
    direction = 'float',
    on_open = function(term)
        -- neomd navigates with j/k, so the global `jk` terminal escape from
        -- plugin/terminal.lua would fire on every quick j-then-k. neomd has
        -- its own quit and <Leader>M toggles the float away.
        pcall(vim.keymap.del, 't', 'jk', { buffer = term.bufnr })
    end,
})

vim.keymap.set({ 'n', 't' }, '<Leader>M', function()
    neomd:toggle()
end, { desc = 'Toggle Mail (neomd)' })
