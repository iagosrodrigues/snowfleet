require("trouble").setup {}

vim.keymap.set("n", "<leader>tt", function()
    require("trouble").toggle { mode = "diagnostics" }
end)

vim.keymap.set("n", "[t", function()
    require("trouble").prev { mode = "diagnostics", jump = true }
end)

vim.keymap.set("n", "]t", function()
    require("trouble").next { mode = "diagnostics", jump = true }
end)
