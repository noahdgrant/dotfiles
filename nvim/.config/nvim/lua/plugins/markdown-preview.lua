-- https://github.com/iamcco/markdown-preview.nvim
-- Its preview server is downloaded by the hook in config/pack-hooks.lua
vim.pack.add({ "https://github.com/iamcco/markdown-preview.nvim" })

vim.keymap.set("n", "<leader>mp", "<cmd>MarkdownPreviewToggle<CR>", { desc = "[m]arkdown [p]review" })
