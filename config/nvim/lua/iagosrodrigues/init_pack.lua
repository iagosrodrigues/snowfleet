-- Keep the runtime plugins disabled by the previous configuration.
vim.g.loaded_gzip = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_tutor_mode_plugin = 1
vim.g.loaded_nvim_zip_plugin = 1

vim.api.nvim_create_autocmd("PackChanged", {
    group = vim.api.nvim_create_augroup("PluginBuilds", { clear = true }),
    callback = function(event)
        local data = event.data
        if data.kind ~= "install" and data.kind ~= "update" then
            return
        end
        if data.spec.name == "nvim-treesitter" then
            if not data.active then
                vim.cmd.packadd "nvim-treesitter"
            end
            vim.cmd "TSUpdate"
        end
    end,
})

-- Dependencies come first. The lockfile preserves installed revisions;
-- versions below specify what future vim.pack.update() calls follow.
vim.pack.add({
    { src = "https://github.com/nvim-tree/nvim-web-devicons.git", version = "master" },
    { src = "https://github.com/folke/tokyonight.nvim.git", version = "main" },
    { src = "https://github.com/rafamadriz/friendly-snippets.git", version = "main" },
    { src = "https://github.com/saghen/blink.cmp.git", version = vim.version.range "1" },
    { src = "https://github.com/mason-org/mason.nvim.git", version = "main" },
    { src = "https://github.com/neovim/nvim-lspconfig.git", version = "master" },
    { src = "https://github.com/mason-org/mason-lspconfig.nvim.git", version = "main" },
    { src = "https://github.com/j-hui/fidget.nvim.git", version = "main" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter.git", version = "main" },
    { src = "https://github.com/laytan/cloak.nvim.git", version = "main" },
    { src = "https://github.com/stevearc/conform.nvim.git", version = "master" },
    { src = "https://github.com/lewis6991/gitsigns.nvim.git", version = "main" },
    { src = "https://github.com/sindrets/diffview.nvim.git", version = "main" },
    { src = "https://github.com/tpope/vim-fugitive.git", version = "master" },
    { src = "https://github.com/tpope/vim-rhubarb.git", version = "master" },
    { src = "https://github.com/stevearc/oil.nvim.git", version = "master" },
    { src = "https://github.com/folke/trouble.nvim.git", version = "main" },
    { src = "https://github.com/tpope/vim-sleuth.git", version = "master" },
    { src = "https://github.com/folke/lazydev.nvim.git", version = "main" },
    { src = "https://github.com/folke/flash.nvim.git", version = "main" },
    { src = "https://github.com/nvim-mini/mini.nvim.git", version = "main" },
    { src = "https://github.com/mbbill/undotree.git", version = "master" },
}, { load = true })

-- Apply the theme before configuring plugins that define highlights.
require "iagosrodrigues.plugins.colorscheme"
require "iagosrodrigues.plugins.treesitter"
require "iagosrodrigues.plugins.completion"
require "iagosrodrigues.plugins.lsp"
require "iagosrodrigues.plugins.cloak"
require "iagosrodrigues.plugins.conform"
require "iagosrodrigues.plugins.git"
require "iagosrodrigues.plugins.oil"
require "iagosrodrigues.plugins.picker"
require "iagosrodrigues.plugins.trouble"
require "iagosrodrigues.plugins.utils"
