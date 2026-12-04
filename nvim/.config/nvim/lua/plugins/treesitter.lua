-- https://github.com/nvim-treesitter/nvim-treesitter
-- The `main` branch is the maintained rewrite (`master` is frozen). It only
-- installs parsers; highlighting and indent are turned on per buffer below.
-- Needs the `tree-sitter` CLI on PATH to build parsers.
vim.pack.add({ { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" } })

local ts = require("nvim-treesitter")

ts.install({
    "bash",
    "c",
    "cpp",
    "diff",
    "lua",
    "luadoc",
    "markdown",
    "markdown_inline",
    "python",
    "query",
    "rust",
    "terraform",
    "hcl",
    "toml",
    "vim",
    "vimdoc",
    "yaml",
})

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("custom-treesitter", { clear = true }),
    callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then
            return
        end

        -- Install missing parsers on demand
        if not vim.list_contains(ts.get_installed(), lang) then
            if not vim.list_contains(ts.get_available(), lang) then
                return
            end
            ts.install(lang):await(function()
                if vim.api.nvim_buf_is_valid(args.buf) then
                    pcall(vim.treesitter.start, args.buf, lang)
                end
            end)
            return
        end

        if pcall(vim.treesitter.start, args.buf, lang) then
            if lang ~= "ruby" then
                vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
        end
    end,
})
