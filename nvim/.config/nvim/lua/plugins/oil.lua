-- https://github.com/stevearc/oil.nvim
-- Edit directories like a buffer: rename, create, move and delete files by
-- editing text, then :w to apply. Also opens instead of netrw for `nvim .`.
--   <CR> open    -  parent dir    _  cwd    g.  toggle hidden files
--   <C-s> open in vsplit   <C-h> open in split   <C-p> preview   g?  help
vim.pack.add({ "https://github.com/stevearc/oil.nvim" })

require("oil").setup({
    default_file_explorer = true,
    view_options = {
        show_hidden = true,
    },
})

vim.keymap.set("n", "<leader>od", "<cmd>Oil<cr>", { desc = "[o]pen [d]irectory" })
vim.keymap.set("n", "-", "<cmd>Oil<cr>", { desc = "open parent directory" })
vim.keymap.set("n", "<leader>cd", function()
    require("oil").close()
end, { desc = "[c]lose [d]irectory" })
