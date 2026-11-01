local extra = require "mini.extra"
local pick = require "mini.pick"

pick.setup {}
extra.setup {}

vim.keymap.set("n", "<leader>pf", pick.builtin.files, { desc = "Find files" })
vim.keymap.set("n", "<C-p>", function()
    extra.pickers.git_files { scope = "tracked" }
end, { desc = "Find tracked Git files" })
vim.keymap.set("n", "<leader>pws", function()
    pick.builtin.grep { tool = "rg", pattern = vim.fn.expand "<cword>", method = "plain" }
end, { desc = "Search word under cursor" })
vim.keymap.set("n", "<leader>pWs", function()
    pick.builtin.grep { tool = "rg", pattern = vim.fn.expand "<cWORD>", method = "plain" }
end, { desc = "Search WORD under cursor" })
vim.keymap.set("n", "<leader>ps", function()
    pick.builtin.grep_live { tool = "rg" }
end, { desc = "Search project live" })
vim.keymap.set("n", "<leader>vh", pick.builtin.help, { desc = "Find help tags" })
