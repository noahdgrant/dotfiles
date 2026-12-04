-- Build steps run after vim.pack installs or updates a plugin (replaces lazy.nvim's `build`)

vim.api.nvim_create_autocmd("PackChanged", {
    group = vim.api.nvim_create_augroup("custom-pack-hooks", { clear = true }),
    callback = function(ev)
        local name, kind, path = ev.data.spec.name, ev.data.kind, ev.data.path
        if kind ~= "install" and kind ~= "update" then
            return
        end

        local function load()
            if not ev.data.active then
                vim.cmd.packadd(name)
            end
        end

        if name == "telescope-fzf-native.nvim" then
            local result = vim.system({ "make" }, { cwd = path }):wait()
            if result.code ~= 0 then
                vim.notify("telescope-fzf-native build failed:\n" .. result.stderr, vim.log.levels.ERROR)
            end
        elseif name == "nvim-treesitter" and kind == "update" then
            load()
            vim.cmd("TSUpdate")
        elseif name == "markdown-preview.nvim" then
            load()
            vim.fn["mkdp#util#install"]()
        end
    end,
})
