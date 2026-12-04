-- https://github.com/saghen/blink.cmp
-- Completion. Uses Neovim's built-in vim.snippet and registers its LSP
-- capabilities automatically. Following release tags gets the prebuilt
-- fuzzy-matcher binary.
vim.pack.add({
    { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") },
    -- Adds a number of user-friendly snippets
    "https://github.com/rafamadriz/friendly-snippets",
})

require("blink.cmp").setup({
    -- "default" preset:
    --   <C-n>/<C-p> next/previous item, <C-y> accept, <C-space> open menu / docs,
    --   <C-e> close, <C-b>/<C-f> scroll docs, <C-k> signature help
    keymap = { preset = "default" },
    completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 300 },
    },
    sources = {
        default = { "lsp", "snippets", "path" },
    },
    signature = { enabled = true },
    fuzzy = { implementation = "prefer_rust_with_warning" },
})
