return {
    -- Auto-close parentheses, brackets, quotes
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = {
            check_ts = true,
        },
    },

    -- Auto-close and auto-rename HTML/JSX/Vue/Astro/Angular tags (VSCode-like)
    {
        "windwp/nvim-ts-autotag",
        event = { "BufReadPre", "BufNewFile" },
        opts = {
            aliases = {
                ["htmlangular"] = "html",
            },
        },
    },

    -- Git signs in gutter
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = {
            signs = {
                add = { text = "│" },
                change = { text = "│" },
                delete = { text = "_" },
                topdelete = { text = "‾" },
                changedelete = { text = "~" },
                untracked = { text = "┆" },
            },
            on_attach = function(bufnr)
                local gs = package.loaded.gitsigns
                local map = function(mode, l, r, desc)
                    vim.keymap.set(mode, l, r, { buffer = bufnr, desc = "Git: " .. desc })
                end

                map("n", "]h", function()
                    gs.nav_hunk("next")
                end, "Next Hunk")
                map("n", "[h", function()
                    gs.nav_hunk("prev")
                end, "Prev Hunk")
                map("n", "<leader>hs", gs.stage_hunk, "Stage Hunk")
                map("n", "<leader>hr", gs.reset_hunk, "Reset Hunk")
                map("n", "<leader>hp", gs.preview_hunk, "Preview Hunk")
                map("n", "<leader>hb", function()
                    gs.blame_line({ full = true })
                end, "Blame Line")
            end,
        },
    },

    -- Which-Key interactive helper
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            preset = "modern",
            spec = {
                { "<leader>b", group = "Buffers" },
                { "<leader>c", group = "Code" },
                { "<leader>f", group = "Find" },
                { "<leader>h", group = "Git Hunks" },
                { "<leader>m", group = "Markdown" },
                { "<leader>r", group = "Rename" },
            },
        },
    },

    -- Comment toggle with gcc / gc
    {
        "numToStr/Comment.nvim",
        event = { "BufReadPost", "BufNewFile" },
        opts = {},
    },
}
