return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local ok, ts = pcall(require, "nvim-treesitter")
            if not ok or type(ts.install) ~= "function" then
                vim.notify(
                    "nvim-treesitter necesita actualizarse a la rama 'main'. Ejecuta :Lazy sync",
                    vim.log.levels.WARN
                )
                return
            end

            ts.setup({})

            local parsers = {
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
                "query",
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
                "angular",
                "graphql",
            }

            local installed = ts.get_installed()
            local available = type(ts.get_available) == "function" and ts.get_available() or nil
            local missing = vim.tbl_filter(function(lang)
                if vim.tbl_contains(installed, lang) then
                    return false
                end
                if available and not vim.tbl_contains(available, lang) then
                    return false
                end
                return true
            end, parsers)

            if #missing > 0 then
                if vim.fn.executable("tree-sitter") == 1 then
                    ts.install(missing)
                else
                    vim.notify_once(
                        "Instala 'tree-sitter-cli' (sudo pacman -S tree-sitter-cli) para compilar parsers adicionales de nvim-treesitter.",
                        vim.log.levels.WARN
                    )
                end
            end

            vim.treesitter.language.register("bash", "zsh")
            vim.treesitter.language.register("angular", "htmlangular")

            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("NyveruneTreesitter", { clear = true }),
                callback = function(args)
                    local buf = args.buf
                    if vim.bo[buf].buftype ~= "" then
                        return
                    end

                    local lang = vim.treesitter.language.get_lang(args.match)
                    if not lang then
                        return
                    end

                    if not pcall(vim.treesitter.start, buf, lang) then
                        return
                    end

                    if vim.treesitter.query.get(lang, "indents") then
                        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                    end

                    local win = vim.fn.bufwinid(buf)
                    if win ~= -1 and vim.treesitter.query.get(lang, "folds") then
                        vim.wo[win].foldmethod = "expr"
                        vim.wo[win].foldexpr = "v:lua.vim.treesitter.foldexpr()"
                    end
                end,
            })
        end,
    },
}
