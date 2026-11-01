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

map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

map("n", "J", "mzJ`z")
map("n", "Y", "yg$")
map("x", "<leader>p", '"_dP')
map("n", "=ap", "ma=ap'a")
map("n", "<leader>zig", "<cmd>LspRestart<CR>")

map({ "n", "v" }, "<leader>y", '"+y')
map("n", "<leader>Y", '"+Y')

map("i", "<C-c>", "<Esc>")

map({ "n", "v" }, "<leader>d", '"_d')

map("v", "Q", "<nop>")

map("v", "<leader>ex", function()
    require("iagosrodrigues.explain").explain()
end, { desc = "Explain selection with Claude" })

map("n", "<C-k>", "<cmd>cnext<CR>zz")
map("n", "<C-j>", "<cmd>cprev<CR>zz")
map("n", "<leader>k", "<cmd>lnext<CR>zz")
map("n", "<leader>j", "<cmd>lprev<CR>zz")
