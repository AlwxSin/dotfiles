---@module "snacks"
return {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
        -- your configuration comes here
        -- or leave it empty to use the default settings
        -- refer to the configuration section below
        debug = { enabled = true },
        scratch = { enabled = true },
        toggle = { enabled = true },
        notifier = { enabled = true },
        picker = {
            enabled = true,
            -- actions = {
            --     ["<S-CR>"] = "edit_vsplit",
            -- },
            win = {
                input = {
                    keys = {
                        ["<c-s>"] = { "edit_vsplit", mode = { "i", "n" } },
                    },
                },
                list = {
                    keys = {
                        ["<c-s>"] = "edit_vsplit",
                    },
                },
                --
            },
        },
        explorer = { enabled = true },
    },
    keys = {
        {
            "<leader>.",
            function()
                Snacks.scratch()
            end,
            desc = "Toggle Scratch Buffer",
        },
        {
            "<leader>S",
            function()
                Snacks.scratch.select()
            end,
            desc = "Select Scratch Buffer",
        },
        {
            "<leader>snh",
            function()
                Snacks.notifier.show_history()
            end,
            desc = "Show notifications history",
        },
        {
            "<C-n>",
            function()
                Snacks.explorer({ hidden = true, ignored = true, follow = true, exclude = { ".git" }, })
            end,
            desc = "Toggle explorer",
        },

        -- pickers
        {
            "<C-p>",
            function()
                Snacks.picker.files({ hidden = true, ignored = true, follow = true, exclude = { ".git" }, })
            end,
            desc = "Find files in current project",
        },
        {
            "<leader>fg",
            function()
                Snacks.picker.grep()
            end,
            desc = "[F]ind in files [g]rep",
        },
        {
            "<leader>fb",
            function()
                Snacks.picker.buffers()
            end,
            desc = "[F]ind in [b]uffers",
        },
        {
            "<leader>fB",
            function()
                Snacks.picker.lines()
            end,
            desc = "[F]ind in current [B]uffers",
        },
        {
            "<leader>fD",
            function()
                Snacks.picker.diagnostics()
            end,
            desc = "[F]ind in [D]iagnostics",
        },
        {
            "<leader>fl",
            function()
                Snacks.picker.git_log()
            end,
            desc = "[F]ind in [g]it [l]og",
        },
        {
            "<leader>ff",
            function()
                Snacks.picker.git_log_file()
            end,
            desc = "[F]ind in [g]it [f]ile log",
        },
        {
            "<leader>fp",
            function()
                Snacks.picker.pickers()
            end,
            desc = "[F]ind in [p]ickers",
        },
    },
    init = function()
        vim.api.nvim_create_autocmd("User", {
            pattern = "VeryLazy",
            callback = function()
                -- Setup some globals for debugging (lazy-loaded)
                _G.dd = function(...)
                    Snacks.debug.inspect(...)
                end
                _G.bt = function()
                    Snacks.debug.backtrace()
                end
                vim.print = _G.dd -- Override print to use snacks for `:=` command

                -- Create some toggle mappings
                Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
                Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
                Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>uL")
                Snacks.toggle.diagnostics():map("<leader>ud")
                Snacks.toggle.line_number():map("<leader>ul")
                Snacks.toggle
                    .option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2 })
                    :map("<leader>uc")
                Snacks.toggle.treesitter():map("<leader>uT")
                Snacks.toggle
                    .option("background", { off = "light", on = "dark", name = "Dark Background" })
                    :map("<leader>ub")
                Snacks.toggle.inlay_hints():map("<leader>uh")
                Snacks.toggle.indent():map("<leader>ug")
                Snacks.toggle.dim():map("<leader>uD")
            end,
        })
    end,
}
