-- Native 0.12 autocomplete: buffer/path/etc. sources without a trigger key
vim.o.autocomplete = true

-- Wait until typing pauses before popping the menu up; it's distracting when
-- it fires on every keystroke mid-word.
vim.o.autocompletedelay = 1000

-- Telescope is itself a fuzzy-finder, so the native popup just fights it.
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('UserNoAutocompleteInTelescope', {}),
    pattern = 'TelescopePrompt',
    callback = function(ev)
        vim.b[ev.buf].user_no_autocomplete = true
        vim.bo[ev.buf].autocomplete = false
    end,
})

-- 'autocompletedelay' only covers completions that start on a keyword
-- character. Anywhere else -- the '.' in `vim.`, '::' in Rust, or the empty
-- line you just opened with `o` -- Neovim takes insexpand.c's
-- compl_from_nonkeyword path, which skips the buffer/path sources entirely and
-- pops the LSP menu the moment the server answers, roughly 50-200ms, delay
-- ignored. Those are exactly the keystrokes where the menu felt most eager.
--
-- So autocompletion is only on while there's a word being typed: off on
-- entering insert (an `o` on a blank line has no prefix to complete), off for
-- the duration of a non-keyword character, and on again at the next keyword
-- one. `vim.` and a fresh `o` stay quiet; `vim.ap` and `cons` still complete,
-- now via the keyword path that honours the delay.
local autocomplete_group = vim.api.nvim_create_augroup('UserAutocompleteDelay', {})

-- Buffers that opted out entirely (Telescope, above) must keep their 'false'.
local function set_autocomplete(enabled)
    return function()
        if not vim.b.user_no_autocomplete then
            vim.bo.autocomplete = enabled()
        end
    end
end

vim.api.nvim_create_autocmd('InsertCharPre', {
    group = autocomplete_group,
    callback = set_autocomplete(function()
        return vim.fn.match(vim.v.char, '\\k') >= 0
    end),
})

vim.api.nvim_create_autocmd('InsertEnter', {
    group = autocomplete_group,
    callback = set_autocomplete(function()
        return false
    end),
})

-- Never leave a buffer stuck with autocompletion off.
vim.api.nvim_create_autocmd('InsertLeave', {
    group = autocomplete_group,
    callback = set_autocomplete(function()
        return true
    end),
})

-- Don't auto-select or auto-insert a popup item: only <C-n>/<C-p> should
-- choose a completion, and only <C-y>/<Tab> should accept it. Without
-- noinsert/noselect, typing any non-popup key (e.g. '.') accepts the
-- currently highlighted match — see :help ins-completion-menu.
vim.opt.completeopt = { 'menu', 'menuone', 'noinsert', 'noselect', 'popup', 'fuzzy' }

-- Include 'omnifunc' (= LSP, set on LspAttach) as a native autocomplete
-- source, so LSP results appear alongside buffer/path/tag matches.
vim.opt.complete:append('o')

-- Built-in LSP completion (Neovim 0.12+), enabled per-buffer via LspAttach.
-- No autotrigger: results already reach the popup through 'omnifunc' (the 'o'
-- in 'complete' above), and autotrigger would fire the menu instantly on the
-- server's trigger characters, ignoring 'autocompletedelay'. Enabling it here
-- still buys us the resolve popup and the side effects (snippets, import
-- text edits) when an item is accepted.
vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('UserLspCompletion', {}),
    callback = function(ev)
        vim.lsp.completion.enable(true, ev.data.client_id, ev.buf)
    end,
})

-- Use Tab to accept the selected completion item
vim.keymap.set('i', '<Tab>', function()
    if vim.fn.pumvisible() == 1 then
        return '<C-y>'
    end
    return '<Tab>'
end, { expr = true })
