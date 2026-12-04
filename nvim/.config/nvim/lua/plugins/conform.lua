vim.pack.add({
    -- https://github.com/stevearc/conform.nvim
    "https://github.com/stevearc/conform.nvim",
    -- https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim
    "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
})

-- Runs formatters on save, and falls back to the LSP's formatter
-- (ruff, rust_analyzer, clangd, taplo...) when none is listed.
require("conform").setup({
    formatters_by_ft = {
        lua = { "stylua" },
        python = { "isort", "black" },
        terraform = { "terraform_fmt" },
        ["terraform-vars"] = { "terraform_fmt" },
    },
    default_format_opts = {
        lsp_format = "fallback",
    },
    format_on_save = {
        timeout_ms = 1000,
    },
})

vim.keymap.set("n", "<leader>ff", function()
    require("conform").format({ async = true })
end, { desc = "[f]ormat [f]ile" })

-- Installs the formatters above (and other non-LSP tools) through mason
require("mason-tool-installer").setup({
    -- tree-sitter-cli builds treesitter parsers (see treesitter.lua)
    ensure_installed = { "stylua", "black", "isort", "clang-format", "tree-sitter-cli" },
})
