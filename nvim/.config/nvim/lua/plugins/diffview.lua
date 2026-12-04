-- https://github.com/sindrets/diffview.nvim
vim.pack.add({ "https://github.com/sindrets/diffview.nvim" })

vim.keymap.set("n", "<leader>do", "<cmd>DiffviewOpen<CR>", { desc = "[d]iffview [o]pen" })
vim.keymap.set("n", "<leader>dc", "<cmd>DiffviewClose<CR>", { desc = "[d]iffview [c]lose" })
