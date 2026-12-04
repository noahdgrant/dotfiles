-- :help lsp
--
-- Neovim 0.11+ configures servers natively with vim.lsp.config() and turns them on
-- with vim.lsp.enable(). nvim-lspconfig only ships the per-server defaults (lsp/*.lua),
-- and mason-lspconfig calls vim.lsp.enable() for every server mason installed.
--
-- Built-in LSP keymaps (no need to set them yourself):
--   grn  rename                    gra  code action
--   grr  references                gri  implementation
--   grt  type definition           gO   document symbols
--   K    hover (press again to enter the float)
--   <C-s> (insert) signature help
--   ]d / [d  next/previous diagnostic
--   <C-]> go to definition, <C-t> jump back
vim.pack.add({
    -- https://github.com/mason-org/mason.nvim
    "https://github.com/mason-org/mason.nvim",
    -- https://github.com/mason-org/mason-lspconfig.nvim
    "https://github.com/mason-org/mason-lspconfig.nvim",
    -- https://github.com/neovim/nvim-lspconfig
    "https://github.com/neovim/nvim-lspconfig",
    -- https://github.com/folke/lazydev.nvim
    "https://github.com/folke/lazydev.nvim",
})

require("mason").setup()

-- Mason builds Python tools (pylsp, black, isort...) on the first `python3` on PATH.
-- With a project venv active that is the venv's interpreter, and the tools break
-- once that venv is deleted. Warn before installing or updating from inside one.
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("custom-mason-venv-warning", { clear = true }),
    pattern = "mason",
    callback = function()
        if vim.env.VIRTUAL_ENV then
            vim.notify(
                "A Python venv is active (" .. vim.env.VIRTUAL_ENV .. ").\n"
                    .. "Mason would build Python tools on it. Deactivate it and restart Neovim before installing or updating.",
                vim.log.levels.WARN
            )
        end
    end,
})

-- Lua types for the Neovim API in config/plugin files (only acts on Lua buffers)
require("lazydev").setup({
    library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
    },
})

-- Per-server overrides. These merge on top of nvim-lspconfig's defaults.

-- Disable all formatting and linting because I am using Ruff for that
-- I just want the LSP part of this
vim.lsp.config("pylsp", {
    settings = {
        pylsp = {
            plugins = {
                autopep8 = { enabled = false },
                yapf = { enabled = false },
                rope_rename = { enabled = false },
                flake8 = { enabled = false },
                mccabe = { enabled = false },
                pycodestyle = { enabled = false },
                pyflakes = { enabled = false },
                pylint = { enabled = false },
            },
        },
    },
})

vim.lsp.config("clangd", {
    cmd = {
        "clangd",
        "--background-index",
        "--clang-tidy",
        "--header-insertion=never",
        "--query-driver=**/arm-zephyr-eabi-*,**/arm-none-eabi-*",
    },
})

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("custom-lsp-attach", { clear = true }),
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client.name == "clangd" then
            vim.keymap.set(
                "n",
                "<leader>sf",
                "<cmd>LspClangdSwitchSourceHeader<cr>",
                { buffer = args.buf, desc = "switch between source and header file" }
            )
        end
    end,
})

-- Installs these servers and calls vim.lsp.enable() on every installed server.
-- Formatters are installed by mason-tool-installer in conform.lua.
require("mason-lspconfig").setup({
    ensure_installed = {
        "clangd",
        "lua_ls",
        "marksman",
        "pylsp",
        "pyright",
        "ruff",
        "rust_analyzer",
        "taplo",
        "terraformls",
        "tflint",
        "yamlls",
    },
    automatic_enable = {
        -- stylua is installed as a formatter (see conform.lua), not used as an LSP
        exclude = { "stylua" },
    },
})
