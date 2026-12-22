return {
    {
        "MeanderingProgrammer/render-markdown.nvim",
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "nvim-tree/nvim-web-devicons",
        },
        ft = { "markdown" },
        cmd = { "RenderMarkdown" },
        keys = {
            { "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Toggle Markdown Render" },
        },
        opts = {
            heading = {
                sign = false,
                position = "inline",
                icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
            },
            code = {
                sign = false,
                width = "block",
                left_pad = 1,
                right_pad = 2,
                border = "thin",
            },
            checkbox = {
                unchecked = { icon = "󰄱 " },
                checked = { icon = "󰄲 " },
            },
            bullet = {
                icons = { "●", "○", "◆", "◇" },
            },
            pipe_table = {
                style = "full",
            },
            completions = {
                lsp = { enabled = true },
            },
        },
        config = function(_, opts)
            require("render-markdown").setup(opts)

            local function apply_markdown_opts(buf)
                local win = vim.fn.bufwinid(buf)
                if win ~= -1 then
                    vim.wo[win].wrap = true
                    vim.wo[win].linebreak = true
                    vim.wo[win].conceallevel = 2
                end
                vim.bo[buf].tabstop = 2
                vim.bo[buf].shiftwidth = 2
            end

            local current = vim.api.nvim_get_current_buf()
            if vim.bo[current].filetype == "markdown" then
                apply_markdown_opts(current)
            end

            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("NyveruneMarkdown", { clear = true }),
                pattern = "markdown",
                callback = function(args)
                    apply_markdown_opts(args.buf)
                end,
            })
        end,
    },
}
