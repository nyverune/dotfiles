return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "master",
        build = ":TSUpdate",
        event = { "BufReadPost", "BufNewFile" },
        opts = {
            ensure_installed = {
                "c",
                "cpp",
                "python",
                "rust",
                "markdown",
                "markdown_inline",
                "lua",
                "luadoc",
                "vim",
                "vimdoc",
                "bash",
                "json",
                "json5",
                "jsonc",
                "yaml",
                "toml",
                "html",
                "css",
                "javascript",
                "typescript",
                "tsx",
                "vue",
                "astro",
                "svelte",
                "graphql",
            },
            auto_install = true,
            highlight = {
                enable = true,
                additional_vim_regex_highlighting = false,
            },
            indent = {
                enable = true,
            },
        },
        config = function(_, opts)
            require("nvim-treesitter.configs").setup(opts)
        end,
    },
}
