-- Plugin management via vim.pack (Neovim 0.12+)

-- Dev plugins, loaded from local checkouts via the runtimepath. A checkout
-- that isn't on this machine is skipped; its config (which goes through
-- utils.with_plugin) is then skipped too.
local dev_plugins = {
    '~/Work/ThirdParty/neogit',
    '~/Work/Tools/nvim/oversight-nvim',
    '~/Work/Tools/nvim/spacetime.nvim',
    '~/Work/Tools/nvim/gh-board.nvim',
    '~/Work/Tools/nvim/neojj',
    '~/Work/Tools/canon-languages/nvim',
}
for _, path in ipairs(dev_plugins) do
    path = vim.fn.expand(path)
    if vim.fn.isdirectory(path) == 1 then
        vim.opt.rtp:prepend(path)
    end
end

-- Build hooks (must be registered before vim.pack.add)
vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
        local name, kind = ev.data.spec.name, ev.data.kind
        if kind ~= 'install' and kind ~= 'update' then
            return
        end
        if name == 'telescope-fzf-native.nvim' then
            vim.system({ 'make' }, { cwd = ev.data.path }):wait()
        elseif name == 'nvim-asciidoc-preview' then
            -- The preview is served by a Node app that needs its dependencies.
            vim.system(
                { 'npm', 'install', '--omit=dev', '--no-save' },
                { cwd = ev.data.path .. '/server' }
            )
                :wait()
        end
    end,
})

-- All remote plugins
local plugins = {
    'https://github.com/loctvl842/monokai-pro.nvim',
    'https://github.com/stevearc/conform.nvim',
    'https://github.com/kylechui/nvim-surround',
    'https://github.com/tpope/vim-abolish',
    'https://github.com/Wansmer/treesj',
    'https://github.com/dawsers/edit-code-block.nvim',
    'https://github.com/echasnovski/mini.nvim',
    'https://github.com/folke/trouble.nvim',
    'https://github.com/nvim-treesitter/nvim-treesitter',
    'https://github.com/juxt/nvim-allium',
    'https://github.com/purescript-contrib/purescript-vim',
    'https://github.com/bakudankun/pico-8.vim',
    'https://github.com/MeanderingProgrammer/render-markdown.nvim',
    'https://github.com/toitware/ide-tools',
    'https://github.com/nvim-telescope/telescope.nvim',
    'https://github.com/nvim-lua/plenary.nvim',
    'https://github.com/nvim-telescope/telescope-ui-select.nvim',
    'https://github.com/nvim-telescope/telescope-fzf-native.nvim',
    'https://github.com/stevearc/oil.nvim',
    'https://github.com/stevearc/aerial.nvim',
    'https://github.com/akinsho/toggleterm.nvim',
    'https://github.com/coder/claudecode.nvim',
    'https://github.com/lewis6991/gitsigns.nvim',
    'https://github.com/sindrets/diffview.nvim',
    'https://github.com/mfussenegger/nvim-dap',
    'https://github.com/rcarriga/nvim-dap-ui',
    'https://github.com/nvim-neotest/nvim-nio',
    'https://github.com/theHamsta/nvim-dap-virtual-text',
    'https://github.com/tpope/vim-dadbod',
    'https://github.com/google/executor.nvim',
    'https://github.com/MunifTanjim/nui.nvim',
    'https://github.com/iamcco/markdown-preview.nvim',
    'https://github.com/tigion/nvim-asciidoc-preview',
    'https://github.com/bngarren/checkmate.nvim',
    'https://github.com/hat0uma/csvview.nvim',
}

-- Install any missing plugins, and put them all on the runtimepath
vim.pack.add(plugins)

-- Load all plugin configs
require('plugins.completion')
require('plugins.editing')
require('plugins.interface')
require('plugins.languages')
require('plugins.navigation')
require('plugins.terminals')
require('plugins.tools')
require('plugins.personal')
