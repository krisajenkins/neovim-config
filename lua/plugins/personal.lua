-- Dev plugins, loaded from local checkouts (see lua/config/pack.lua). Each is
-- configured only if its checkout is present on this machine.
local utils = require('utils')

-- Oversight
utils.with_plugin('oversight', function(oversight)
    oversight.setup()
end)

-- NeoJJ
utils.with_plugin('neojj', function(neojj)
    neojj.setup({
        diff = { inline = false, fold = true },
    })

    utils.set_leader_mappings({
        { keys = 'js', fn = neojj.jj_status, desc = 'JJ Status' },
        { keys = 'jl', fn = neojj.jj_log, desc = 'JJ Log' },
        { keys = 'ja', fn = neojj.jj_annotate, desc = 'JJ Annotate' },
    })
end)

-- Spacetime
utils.with_plugin('spacetime', function(spacetime)
    spacetime.setup({})
end)

-- gh_board
utils.with_plugin('gh-board', function(gh_board)
    gh_board.setup({
        owner = 'clockworklabs',
        project = 40,
        filter = {
            priority = 'High',
        },
    })
end)
