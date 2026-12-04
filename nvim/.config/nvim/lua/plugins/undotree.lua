-- Built-in undo tree (Neovim 0.12+, :help package-undotree)
-- Moving the cursor in the tree window moves through undo history.
vim.cmd.packadd("nvim.undotree")

vim.keymap.set("n", "<leader>u", "<cmd>Undotree<cr>", { desc = "toggle [u]ndotree" })
