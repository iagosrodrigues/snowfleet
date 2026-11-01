require("blink.cmp").setup {
    fuzzy = { implementation = "rust" },
    keymap = {
        preset = "default",
        ["<Up>"] = false,
        ["<Down>"] = false,
        ["<C-s>;"] = { "snippet_forward", "fallback" },
        ["<C-s>,"] = { "snippet_backward", "fallback" },
        ["<C-s>e"] = {
            function(cmp)
                return cmp.show { providers = { "snippets" } }
            end,
        },
    },
    completion = {
        list = { selection = { auto_insert = false } },
    },
    sources = {
        default = { "lazydev", "lsp", "path", "snippets", "buffer" },
        providers = {
            lazydev = {
                name = "LazyDev",
                module = "lazydev.integrations.blink",
                score_offset = 100,
            },
            snippets = {
                opts = { extended_filetypes = { javascript = { "jsdoc" } } },
            },
        },
    },
    signature = { enabled = true },
}
