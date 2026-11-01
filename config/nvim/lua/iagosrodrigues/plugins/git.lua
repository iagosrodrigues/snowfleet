require("gitsigns").setup {
    signs = {
        add = { text = "┃" },
        change = { text = "┃" },
        delete = { text = "_" },
        topdelete = { text = "‾" },
        changedelete = { text = "~" },
        untracked = { text = "┆" },
    },
    signs_staged = {
        add = { text = "┃" },
        change = { text = "┃" },
        delete = { text = "_" },
        topdelete = { text = "‾" },
        changedelete = { text = "~" },
        untracked = { text = "┆" },
    },
    attach_to_untracked = true,
    current_line_blame_opts = {
        ignore_whitespace = false,
    },
    current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
    update_debounce = 200,
    preview_config = {
        border = "rounded",
    },

    on_attach = function(bufnr)
        vim.keymap.set(
            "n",
            "<leader>H",
            require("gitsigns").preview_hunk,
            { buffer = bufnr, desc = "Preview git hunk" }
        )

        vim.keymap.set("n", "]]", function()
            require("gitsigns").nav_hunk "next"
        end, { buffer = bufnr, desc = "Next git hunk" })

        vim.keymap.set("n", "[[", function()
            require("gitsigns").nav_hunk "prev"
        end, { buffer = bufnr, desc = "Previous git hunk" })
    end,
}

vim.keymap.set("n", "<leader>Gk", function()
    require("gitsigns").nav_hunk("prev", { navigation_message = false })
end, { desc = "Prev Hunk" })
vim.keymap.set("n", "<leader>Gl", function()
    require("gitsigns").blame_line()
end, { desc = "Blame" })
vim.keymap.set("n", "<leader>Gp", function()
    require("gitsigns").preview_hunk()
end, { desc = "Preview Hunk" })
vim.keymap.set("n", "<leader>Gr", function()
    require("gitsigns").reset_hunk()
end, { desc = "Reset Hunk" })
vim.keymap.set("n", "<leader>GR", function()
    require("gitsigns").reset_buffer()
end, { desc = "Reset Buffer" })
vim.keymap.set("n", "<leader>Gj", function()
    require("gitsigns").nav_hunk("next", { navigation_message = false })
end, { desc = "Next Hunk" })
vim.keymap.set("n", "<leader>Gs", function()
    require("gitsigns").stage_hunk()
end, { desc = "Stage Hunk" })
vim.keymap.set("n", "<leader>Gu", function()
    require("gitsigns").undo_stage_hunk()
end, { desc = "Undo Stage Hunk" })
vim.keymap.set("n", "<leader>Gd", function()
    vim.cmd "Gitsigns diffthis HEAD"
end, { desc = "Git Diff HEAD" })
