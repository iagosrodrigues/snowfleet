local autocmd = vim.api.nvim_create_autocmd

autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("highlight-yank", {}),
    desc = "Highlight when yanking (copying) text",
    callback = function()
        vim.hl.on_yank()
    end,
})
