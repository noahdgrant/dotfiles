-- https://github.com/nvim-lualine/lualine.nvim
vim.pack.add({ "https://github.com/nvim-lualine/lualine.nvim" })

require("lualine").setup({
    options = {
        icons_enabled = false,
        theme = "auto",
        component_separators = "|",
        section_separators = "",
    },
    sections = {
        lualine_c = {
            {
                "filename",
                file_status = true,
                newfile_status = false,
                -- 0: Just the filename
                -- 1: Relative path
                -- 2: Absolute path
                -- 3: Absolute path, with tilde as the home directory
                -- 4: Filename and parent dir, with tilde as the home directory
                path = 4,
                symbols = {
                    modified = "[+]",
                    readonly = "[-]",
                },
            },
        },
    },
})
