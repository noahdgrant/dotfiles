-- Vim options

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.splitbelow = true
vim.opt.splitright = true

vim.opt.wrap = false

vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4

vim.opt.smartindent = true

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.schedule(function()
    vim.opt.clipboard = "unnamedplus"
end)

vim.opt.scrolloff = 10
vim.opt.signcolumn = "yes"
vim.opt.isfname:append("@-@")

vim.opt.virtualedit = "block"

vim.opt.inccommand = "split"

vim.opt.smartcase = true
vim.opt.ignorecase = true

vim.opt.termguicolors = true

vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv("HOME") .. "/.vim/undoir"
vim.opt.undofile = true

vim.opt.hlsearch = false
vim.opt.incsearch = true

vim.opt.updatetime = 250

vim.opt.colorcolumn = "80"

vim.opt.showcmd = false
vim.opt.showmode = false

vim.g.have_nerd_font = true

-- Treat every .tf file as Terraform. Neovim guesses from the contents, and an
-- empty new file is otherwise detected as TinyFugue ("tf").
vim.filetype.add({ extension = { tf = "terraform" } })

-- None of my plugins are remote plugins, so skip loading the language providers
-- (also silences their :checkhealth warnings)
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- Rounded borders on all floating windows (hover, diagnostics, signature help)
vim.opt.winborder = "rounded"

-- Show diagnostic messages as virtual text at the end of the line
vim.diagnostic.config({
    virtual_text = true,
    severity_sort = true,
    float = { source = true },
})

-- Turn off "auto comment next line"
local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup

local general = augroup("General Settings", { clear = true })

autocmd("BufEnter", {
    callback = function()
        vim.opt.formatoptions:remove({ "c", "r", "o" })
    end,
    group = general,
    desc = "Disable new line comment",
})
