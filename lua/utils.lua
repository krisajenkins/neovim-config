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

return M
