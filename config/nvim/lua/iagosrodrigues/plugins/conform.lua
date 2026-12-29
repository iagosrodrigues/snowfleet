require("conform").setup {
    formatters_by_ft = {
        lua = { "stylua" },
        nix = { "nixfmt" },
        python = { "ruff_fix", "ruff_format", "ruff_organize_imports" },
        typescript = { "biome-check" },
        typescriptreact = { "biome-check" },
        javascript = { "biome-check" },
        javascriptreact = { "biome-check" },
        json = { "biome-check" },
        html = { "prettier" },
        xml = { "xmlformatter" },
        yaml = { "prettier" },
        css = { "biome-check" },
    },
    format_after_save = {
        lsp_format = "fallback",
    },
}

vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
vim.keymap.set({ "n", "x" }, "grf", function()
    require("conform").format { async = true, lsp_format = "fallback" }
end, { desc = "Format buffer" })
