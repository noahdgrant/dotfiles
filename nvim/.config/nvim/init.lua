-- Plugins are managed by Neovim's built-in plugin manager, vim.pack (:help vim.pack).
--   Update:  :lua vim.pack.update()   (review, then :write to apply or :quit to cancel)
--   Remove:  delete the vim.pack.add() spec, :restart, then :lua vim.pack.del({ "name" })
-- Plugin revisions are pinned in nvim-pack-lock.json. Keep it in git.

-- Must be set before any plugin creates <leader> mappings
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Build steps. Must be defined before the first vim.pack.add() so it runs on install.
require("config.pack-hooks")

require("config.options")
require("config.keymaps")
require("config.auto-commands")

-- Order matters: colorscheme first; mason before LSP and formatters;
-- blink before LSP so its completion capabilities are registered first.
for _, name in ipairs({
    "colorscheme",
    "icons",
    "treesitter",
    "blink",
    "lsp",
    "conform",
    "telescope",
    "undotree",
    "harpoon",
    "lualine",
    "which-key",
    "oil",
    "gitsigns",
    "diffview",
    "markdown-preview",
    "present-nvim",
}) do
    require("plugins." .. name)
end
