------------------------------------------------------------
-- Support Utils
------------------------------------------------------------
local M = {}

---@class LeaderMapping
---@field keys string
---@field fn fun() | string
---@field desc string

---@param mappings LeaderMapping[]
M.set_leader_mappings = function(mappings)
    for _, mapping in ipairs(mappings) do
        vim.keymap.set('n', '<Leader>' .. mapping.keys, mapping.fn, { desc = mapping.desc })
    end
end

---Configure a plugin that may not be installed, such as a dev plugin loaded
---from a local checkout. If its module is on the runtimepath, `configure` is
---called with it; if not, nothing happens.
---
---This checks whether the module exists rather than wrapping `require` in
---`pcall`, so an error inside a plugin that *is* present still surfaces.
---@param name string Module name, as passed to `require`
---@param configure fun(plugin: table)
M.with_plugin = function(name, configure)
    if #vim.loader.find(name) > 0 then
        configure(require(name))
    end
end

-- Put off a plugin's setup until it's first needed. Returns a `load` function
-- that runs `configure` once; call it from keymaps and autocmds. The commands
-- the plugin defines at startup are wrapped to call it too, so typing one
-- directly works as well.
---@param plugin_file string The file defining the commands, e.g. 'plugin/dap.lua'
---@param command_pattern string Lua pattern matching the command names
---@param configure fun()
---@return fun() load
M.lazy_setup = function(plugin_file, command_pattern, configure)
    local loaded = false
    local function load()
        if loaded then
            return
        end
        loaded = true
        -- Re-source the plugin's own file to replace the wrappers.
        vim.cmd.runtime(plugin_file)
        configure()
    end

    local function wrap(name, def)
        vim.api.nvim_create_user_command(name, function(data)
            load()
            local range = nil
            if data.range == 1 then
                range = { data.line2 }
            elseif data.range == 2 then
                range = { data.line1, data.line2 }
            end
            vim.cmd({
                cmd = name,
                args = data.fargs,
                bang = data.bang,
                range = range,
                mods = data.smods,
            })
        end, {
            -- Reported as a string, but counts are only accepted as numbers.
            nargs = tonumber(def.nargs) or def.nargs,
            bang = true,
            range = true,
            complete = def.nargs ~= '0' and function(_, cmdline)
                load()
                return vim.fn.getcompletion(cmdline, 'cmdline')
            end or nil,
        })
    end

    vim.api.nvim_create_autocmd('SourcePost', {
        pattern = '*/' .. plugin_file,
        callback = function()
            if loaded then
                return
            end
            for name, def in pairs(vim.api.nvim_get_commands({})) do
                if name:match(command_pattern) then
                    wrap(name, def)
                end
            end
        end,
    })

    return load
end

return M
