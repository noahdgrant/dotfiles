-- https://github.com/lewis6991/gitsigns.nvim
-- Git changes in the sign column, hunk actions, and inline blame.
vim.pack.add({ "https://github.com/lewis6991/gitsigns.nvim" })

require("gitsigns").setup({
    current_line_blame = false, -- off by default, toggle with <leader>gb
    current_line_blame_formatter = "<author>, <author_time:%m/%d/%y %H:%M:%S> - <summary>",
    on_attach = function(bufnr)
        local gs = require("gitsigns")
        local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end

        -- Jump between hunks (falls back to the normal ]c/[c in diff mode)
        map("n", "]c", function()
            if vim.wo.diff then
                vim.cmd.normal({ "]c", bang = true })
            else
                gs.nav_hunk("next")
            end
        end, "next git hunk")
        map("n", "[c", function()
            if vim.wo.diff then
                vim.cmd.normal({ "[c", bang = true })
            else
                gs.nav_hunk("prev")
            end
        end, "previous git hunk")

        map("n", "<leader>gb", gs.toggle_current_line_blame, "toggle [g]it [b]lame")
        map("n", "<leader>gB", gs.blame, "[g]it [B]lame whole file")
        map("n", "<leader>gp", gs.preview_hunk, "[g]it [p]review hunk")
        map("n", "<leader>gs", gs.stage_hunk, "[g]it [s]tage/unstage hunk")
        map("n", "<leader>gr", gs.reset_hunk, "[g]it [r]eset hunk")
        map("v", "<leader>gs", function()
            gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "[g]it [s]tage/unstage selected lines")
        map("v", "<leader>gr", function()
            gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, "[g]it [r]eset selected lines")
        map("n", "<leader>gS", gs.stage_buffer, "[g]it [S]tage buffer")
        map("n", "<leader>gR", gs.reset_buffer, "[g]it [R]eset buffer")
        map("n", "<leader>gd", gs.diffthis, "[g]it [d]iff against index")

        -- Text object: `ih` selects the hunk under the cursor (e.g. dih, vih)
        map({ "o", "x" }, "ih", gs.select_hunk, "git hunk")
    end,
})
