require("trouble").setup {}

vim.keymap.set("n", "<leader>tt", function()
    require("trouble").toggle { mode = "diagnostics" }
end, { desc = "Toggle Trouble diagnostics" })

vim.keymap.set("n", "[t", function()
    require("trouble").prev { mode = "diagnostics", jump = true }
end, { desc = "Previous Trouble diagnostic" })

vim.keymap.set("n", "]t", function()
    require("trouble").next { mode = "diagnostics", jump = true }
end, { desc = "Next Trouble diagnostic" })
