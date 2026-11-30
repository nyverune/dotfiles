return {
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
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

            require("mason-lspconfig").setup({
                ensure_installed = {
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
                    "volar",          -- Vue LSP
                    "astro",          -- Astro LSP
                    "tailwindcss",    -- Tailwind CSS LSP
                    "html",           -- HTML LSP
                    "cssls",          -- CSS LSP
                    "emmet_ls",       -- Emmet LSP (snippets y autocompletado de etiquetas)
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
                    map("gr", vim.lsp.buf.references, "Goto References")
                    map("gI", vim.lsp.buf.implementation, "Goto Implementation")
                    map("K", vim.lsp.buf.hover, "Hover Documentation")
                    map("<leader>rn", vim.lsp.buf.rename, "Rename Symbol")
                    map("<leader>ca", vim.lsp.buf.code_action, "Code Action")
                    map("<leader>d", vim.diagnostic.open_float, "Show Diagnostics")
                    map("[d", vim.diagnostic.goto_prev, "Previous Diagnostic")
                    map("]d", vim.diagnostic.goto_next, "Next Diagnostic")
                end,
            })

            -- Setup language servers
            local servers = {
                "pyright",
                "rust_analyzer",
                "marksman",
                "lua_ls",
                "bashls",
                "clangd",
                "jsonls",
                "yamlls",
                "taplo",
                "ts_ls",
                "volar",
                "astro",
                "tailwindcss",
                "html",
                "cssls",
                "emmet_ls",
            }

            for _, server in ipairs(servers) do
                local server_opts = {
                    capabilities = capabilities,
                }

                if server == "lua_ls" then
                    server_opts.settings = {
                        Lua = {
                            diagnostics = { globals = { "vim", "Quickshell" } },
                            workspace = { checkThirdParty = false },
                            telemetry = { enable = false },
                        },
                    }
                elseif server == "rust_analyzer" then
                    server_opts.settings = {
                        ["rust-analyzer"] = {
                            checkOnSave = { command = "clippy" },
                            cargo = {
                                allFeatures = true,
                            },
                        },
                    }
                elseif server == "clangd" then
                    server_opts.cmd = {
                        "clangd",
                        "--background-index",
                        "--clang-tidy",
                        "--header-insertion=iwyu",
                        "--completion-style=detailed",
                        "--function-arg-placeholders",
                        "--fallback-style=llvm",
                    }
                elseif server == "bashls" then
                    server_opts.filetypes = { "sh", "bash", "zsh" }
                elseif server == "pyright" then
                    server_opts.settings = {
                        python = {
                            analysis = {
                                typeCheckingMode = "basic",
                                autoSearchPaths = true,
                                useLibraryCodeForTypes = true,
                            },
                        },
                    }
                elseif server == "emmet_ls" then
                    server_opts.filetypes = {
                        "html",
                        "typescriptreact",
                        "javascriptreact",
                        "css",
                        "sass",
                        "scss",
                        "less",
                        "vue",
                        "astro",
                    }
                elseif server == "tailwindcss" then
                    server_opts.filetypes = {
                        "html",
                        "css",
                        "scss",
                        "javascript",
                        "javascriptreact",
                        "typescript",
                        "typescriptreact",
                        "vue",
                        "astro",
                    }
                end

                if vim.lsp.config then
                    vim.lsp.config(server, server_opts)
                    vim.lsp.enable(server)
                else
                    require("lspconfig")[server].setup(server_opts)
                end
            end

            -- UI styling for diagnostic signs
            local signs = { Error = " ", Warn = " ", Hint = "󰌵 ", Info = " " }
            for type, icon in pairs(signs) do
                local hl = "DiagnosticSign" .. type
                vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
            end

            vim.diagnostic.config({
                virtual_text = { prefix = "●" },
                signs = true,
                underline = true,
                update_in_insert = false,
                severity_sort = true,
                float = { border = "rounded" },
            })
        end,
    },
}
