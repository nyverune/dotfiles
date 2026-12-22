return {
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = {
            "mason-org/mason.nvim",
            "mason-org/mason-lspconfig.nvim",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            require("mason").setup({
                ui = {
                    border = "rounded",
                    icons = {
                        package_installed = "✓",
                        package_pending = "➜",
                        package_uninstalled = "✗",
                    },
                },
            })

            local capabilities = require("cmp_nvim_lsp").default_capabilities()

            -- Modern Nvim 0.11+ LspAttach autocommand for keybindings
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("NyveruneLspAttach", { clear = true }),
                callback = function(args)
                    local bufnr = args.buf
                    local map = function(keys, func, desc)
                        vim.keymap.set("n", keys, func, { buffer = bufnr, desc = "LSP: " .. desc })
                    end

                    map("gd", vim.lsp.buf.definition, "Goto Definition")
                    map("gD", vim.lsp.buf.declaration, "Goto Declaration")
                    map("gr", vim.lsp.buf.references, "Goto References")
                    map("gI", vim.lsp.buf.implementation, "Goto Implementation")
                    map("gt", vim.lsp.buf.type_definition, "Goto Type Definition")
                    map("K", vim.lsp.buf.hover, "Hover Documentation")
                    map("<leader>rn", vim.lsp.buf.rename, "Rename Symbol")
                    map("<leader>ca", vim.lsp.buf.code_action, "Code Action")
                    map("<leader>cf", function()
                        vim.lsp.buf.format({ async = true })
                    end, "Format Buffer")
                    map("<leader>d", vim.diagnostic.open_float, "Show Diagnostics")
                    map("[d", function()
                        vim.diagnostic.jump({ count = -1, float = true })
                    end, "Previous Diagnostic")
                    map("]d", function()
                        vim.diagnostic.jump({ count = 1, float = true })
                    end, "Next Diagnostic")
                end,
            })

            -- Global capabilities for all LSP servers
            vim.lsp.config("*", {
                capabilities = capabilities,
            })

            -- Per-server configuration
            vim.lsp.config("lua_ls", {
                settings = {
                    Lua = {
                        runtime = { version = "LuaJIT" },
                        diagnostics = { globals = { "vim", "Quickshell" } },
                        workspace = { checkThirdParty = false },
                        telemetry = { enable = false },
                    },
                },
            })

            vim.lsp.config("rust_analyzer", {
                settings = {
                    ["rust-analyzer"] = {
                        checkOnSave = { command = "clippy" },
                        cargo = { allFeatures = true },
                    },
                },
            })

            vim.lsp.config("clangd", {
                cmd = {
                    "clangd",
                    "--background-index",
                    "--clang-tidy",
                    "--header-insertion=iwyu",
                    "--completion-style=detailed",
                    "--function-arg-placeholders",
                    "--fallback-style=llvm",
                },
            })

            vim.lsp.config("bashls", {
                filetypes = { "sh", "bash", "zsh" },
            })

            vim.lsp.config("pyright", {
                settings = {
                    python = {
                        analysis = {
                            typeCheckingMode = "basic",
                            autoSearchPaths = true,
                            useLibraryCodeForTypes = true,
                        },
                    },
                },
            })

            -- TypeScript + Vue hybrid mode when vue-language-server is installed via Mason
            local vue_ls_path = vim.fn.stdpath("data")
                .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"
            if vim.uv.fs_stat(vue_ls_path) then
                vim.lsp.config("ts_ls", {
                    init_options = {
                        plugins = {
                            {
                                name = "@vue/typescript-plugin",
                                location = vue_ls_path,
                                languages = { "vue" },
                            },
                        },
                    },
                    filetypes = {
                        "typescript",
                        "javascript",
                        "javascriptreact",
                        "typescriptreact",
                        "vue",
                    },
                })
            end

            vim.lsp.config("emmet_ls", {
                filetypes = {
                    "html",
                    "typescriptreact",
                    "javascriptreact",
                    "css",
                    "sass",
                    "scss",
                    "less",
                    "vue",
                    "astro",
                },
            })

            vim.lsp.config("tailwindcss", {
                filetypes = {
                    "html",
                    "css",
                    "scss",
                    "javascript",
                    "javascriptreact",
                    "typescript",
                    "typescriptreact",
                    "vue",
                    "astro",
                },
            })

            local servers = {
                "pyright",        -- Python LSP
                "rust_analyzer",  -- Rust LSP
                "marksman",       -- Markdown LSP
                "lua_ls",         -- Lua LSP
                "bashls",         -- Bash / Shell LSP
                "clangd",         -- C / C++ LSP
                "jsonls",         -- JSON LSP
                "yamlls",         -- YAML LSP
                "taplo",          -- TOML LSP
                "ts_ls",          -- TypeScript / JavaScript / React LSP
                "vue_ls",         -- Vue LSP (replaces legacy volar)
                "astro",          -- Astro LSP
                "tailwindcss",    -- Tailwind CSS LSP
                "html",           -- HTML LSP
                "cssls",          -- CSS LSP
                "emmet_ls",       -- Emmet LSP
            }

            require("mason-lspconfig").setup({
                ensure_installed = servers,
                automatic_enable = true,
            })

            -- Modern Neovim 0.12+ diagnostic configuration (replaces removed sign_define)
            vim.diagnostic.config({
                virtual_text = { prefix = "●", spacing = 2 },
                signs = {
                    text = {
                        [vim.diagnostic.severity.ERROR] = " ",
                        [vim.diagnostic.severity.WARN] = " ",
                        [vim.diagnostic.severity.HINT] = "󰌵 ",
                        [vim.diagnostic.severity.INFO] = " ",
                    },
                },
                underline = true,
                update_in_insert = false,
                severity_sort = true,
                float = { border = "rounded", source = true },
            })
        end,
    },
}
