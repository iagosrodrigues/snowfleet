local map = vim.keymap.set

vim.g.mapleader = " "

map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search" })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Set location list" })
map("n", ";", ":", { desc = "CMD enter command mode" })

map({ "n", "v", "i" }, "<Up>", "<nop>")
map({ "n", "v", "i" }, "<Down>", "<nop>")
map({ "n", "v", "i" }, "<Left>", "<nop>")
map({ "n", "v", "i" }, "<Right>", "<nop>")

map({ "n", "v", "i" }, "<S-Up>", "<nop>")
map({ "n", "v", "i" }, "<S-Down>", "<nop>")
map({ "n", "v", "i" }, "<S-Left>", "<nop>")
map({ "n", "v", "i" }, "<S-Right>", "<nop>")

map("x", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("x", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

map("n", "J", "mzJ`z", { desc = "Join lines keeping cursor" })
map("n", "=ap", "ma=ap'a", { desc = "Indent paragraph keeping cursor" })
map("n", "<leader>zig", "<cmd>lsp restart<CR>", { desc = "Restart LSP clients" })

map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map("n", "<leader>Y", '"+y$', { desc = "Yank to end of line to system clipboard" })

map("i", "<C-c>", "<Esc>")

map({ "n", "x" }, "<leader>d", '"_d', { desc = "Delete without yanking" })

map("x", "<leader>ex", function()
    require("iagosrodrigues.explain").explain()
end, { desc = "Explain selection with Claude" })
