-- The Neovim-specific parts (LuaJIT runtime, the `vim` API, and the types of
-- whichever plugins a file requires) are supplied by lazydev.nvim, set up in
-- lua/plugins/languages.lua.
return {
    cmd = { 'lua-language-server' },
    filetypes = { 'lua' },
    root_markers = { '.luarc.json', '.luarc.jsonc', '.git', '.jj' },
    settings = {
        Lua = {
            diagnostics = {
                globals = { 'MiniTest' },
            },
        },
    },
}
