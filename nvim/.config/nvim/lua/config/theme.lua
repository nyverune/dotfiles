local M = {}

function M.get_wal_colors()
    local path = vim.fn.expand("~/.cache/wal/colors.json")
    if vim.fn.filereadable(path) == 1 then
        local content = vim.fn.readfile(path)
        local ok, data = pcall(vim.fn.json_decode, table.concat(content, ""))
        if ok and data then
            local special = data.special or {}
            local palette = data.colors or {}
            return {
                bg = special.background or "#100D16",
                fg = special.foreground or "#F6F0FC",
                cursor = special.cursor or "#F6F0FC",
                c0 = palette.color0 or "#100D16",
                c1 = palette.color1 or "#FF5C72",
                c2 = palette.color2 or "#75D6A3",
                c3 = palette.color3 or "#FFC36B",
                c4 = palette.color4 or "#72B7FF",
                c5 = palette.color5 or "#A855F7",
                c6 = palette.color6 or "#C084FC",
                c7 = palette.color7 or "#F6F0FC",
                c8 = palette.color8 or "#2E2242",
                c9 = palette.color9 or "#FF5C72",
                c10 = palette.color10 or "#75D6A3",
                c11 = palette.color11 or "#FFC36B",
                c12 = palette.color12 or "#72B7FF",
                c13 = palette.color13 or "#A855F7",
                c14 = palette.color14 or "#C084FC",
                c15 = palette.color15 or "#FFFFFF",
            }
        end
    end
    -- Fallback Nyverune palette
    return {
        bg = "#100D16", fg = "#F6F0FC", cursor = "#F6F0FC",
        c0 = "#181224", c1 = "#FF5C72", c2 = "#75D6A3", c3 = "#FFC36B",
        c4 = "#72B7FF", c5 = "#A855F7", c6 = "#C084FC", c7 = "#F6F0FC",
        c8 = "#2E2242", c9 = "#FF5C72", c10 = "#75D6A3", c11 = "#FFC36B",
        c12 = "#72B7FF", c13 = "#A855F7", c14 = "#C084FC", c15 = "#FFFFFF"
    }
end

function M.apply()
    local c = M.get_wal_colors()
    vim.g.colors_name = "nyverune-wal"
    vim.o.termguicolors = true
    vim.o.background = "dark"

    local set = vim.api.nvim_set_hl

    -- Base Editor
    set(0, "Normal", { fg = c.fg, bg = c.bg })
    set(0, "NormalNC", { fg = c.fg, bg = c.bg })
    set(0, "EndOfBuffer", { fg = c.bg, bg = c.bg })
    set(0, "NormalFloat", { fg = c.fg, bg = c.c0 })
    set(0, "FloatBorder", { fg = c.c5, bg = c.c0 })
    set(0, "FloatTitle", { fg = c.c5, bg = c.c0, bold = true })
    set(0, "Cursor", { fg = c.bg, bg = c.cursor })
    set(0, "CursorLine", { bg = c.c0 })
    set(0, "CursorLineNr", { fg = c.c5, bg = c.c0, bold = true })
    set(0, "CursorLineSign", { bg = c.c0 })
    set(0, "CursorLineFold", { fg = c.c5, bg = c.c0 })
    set(0, "LineNr", { fg = c.c8 })
    set(0, "SignColumn", { bg = c.bg })
    set(0, "FoldColumn", { fg = c.c8, bg = c.bg })
    set(0, "Folded", { fg = c.c6, bg = c.c0, italic = true })
    set(0, "VertSplit", { fg = c.c8, bg = c.bg })
    set(0, "WinSeparator", { fg = c.c8, bg = c.bg })
    set(0, "ColorColumn", { bg = c.c0 })
    set(0, "StatusLine", { fg = c.fg, bg = c.c0 })
    set(0, "StatusLineNC", { fg = c.c8, bg = c.bg })
    set(0, "Pmenu", { fg = c.fg, bg = c.c0 })
    set(0, "PmenuSel", { fg = c.bg, bg = c.c5, bold = true })
    set(0, "PmenuSbar", { bg = c.c0 })
    set(0, "PmenuThumb", { bg = c.c8 })
    set(0, "Visual", { bg = c.c8 })
    set(0, "Search", { fg = c.bg, bg = c.c3 })
    set(0, "IncSearch", { fg = c.bg, bg = c.c5 })
    set(0, "MatchParen", { fg = c.c3, bg = c.c8, bold = true })

    -- Syntax Highlighting
    set(0, "Comment", { fg = c.c8, italic = true })
    set(0, "Constant", { fg = c.c3 })
    set(0, "String", { fg = c.c2 })
    set(0, "Character", { fg = c.c2 })
    set(0, "Number", { fg = c.c3 })
    set(0, "Boolean", { fg = c.c3, bold = true })
    set(0, "Float", { fg = c.c3 })
    set(0, "Identifier", { fg = c.fg })
    set(0, "Function", { fg = c.c4, bold = true })
    set(0, "Statement", { fg = c.c5, bold = true })
    set(0, "Conditional", { fg = c.c5 })
    set(0, "Repeat", { fg = c.c5 })
    set(0, "Label", { fg = c.c5 })
    set(0, "Operator", { fg = c.c6 })
    set(0, "Keyword", { fg = c.c5, bold = true })
    set(0, "Exception", { fg = c.c1 })
    set(0, "PreProc", { fg = c.c6 })
    set(0, "Type", { fg = c.c4 })
    set(0, "Structure", { fg = c.c5 })
    set(0, "Special", { fg = c.c6 })
    set(0, "Underlined", { underline = true })
    set(0, "Error", { fg = c.c1, bold = true })
    set(0, "Todo", { fg = c.bg, bg = c.c3, bold = true })

    -- Treesitter groups
    set(0, "@variable", { fg = c.fg })
    set(0, "@variable.builtin", { fg = c.c6 })
    set(0, "@variable.parameter", { fg = c.c7 })
    set(0, "@variable.member", { fg = c.c6 })
    set(0, "@constant", { fg = c.c3 })
    set(0, "@constant.builtin", { fg = c.c3, bold = true })
    set(0, "@module", { fg = c.c4 })
    set(0, "@number", { fg = c.c3 })
    set(0, "@boolean", { fg = c.c3, bold = true })
    set(0, "@function", { fg = c.c4, bold = true })
    set(0, "@function.builtin", { fg = c.c4 })
    set(0, "@function.method", { fg = c.c4 })
    set(0, "@constructor", { fg = c.c3 })
    set(0, "@keyword", { fg = c.c5, bold = true })
    set(0, "@keyword.function", { fg = c.c5, bold = true })
    set(0, "@keyword.return", { fg = c.c5, bold = true })
    set(0, "@keyword.operator", { fg = c.c6 })
    set(0, "@operator", { fg = c.c6 })
    set(0, "@string", { fg = c.c2 })
    set(0, "@string.escape", { fg = c.c3 })
    set(0, "@type", { fg = c.c4 })
    set(0, "@type.builtin", { fg = c.c4 })
    set(0, "@property", { fg = c.c6 })
    set(0, "@punctuation.bracket", { fg = c.c6 })
    set(0, "@punctuation.delimiter", { fg = c.c7 })
    set(0, "@tag", { fg = c.c5 })
    set(0, "@tag.attribute", { fg = c.c3 })
    set(0, "@tag.delimiter", { fg = c.c8 })
    set(0, "@comment", { fg = c.c8, italic = true })

    -- Treesitter Markdown / Markup groups
    set(0, "@markup.heading.1", { fg = c.c5, bold = true })
    set(0, "@markup.heading.2", { fg = c.c4, bold = true })
    set(0, "@markup.heading.3", { fg = c.c2, bold = true })
    set(0, "@markup.heading.4", { fg = c.c3, bold = true })
    set(0, "@markup.heading.5", { fg = c.c6, bold = true })
    set(0, "@markup.heading.6", { fg = c.c1, bold = true })
    set(0, "@markup.strong", { fg = c.fg, bold = true })
    set(0, "@markup.italic", { fg = c.fg, italic = true })
    set(0, "@markup.strikethrough", { fg = c.c8, strikethrough = true })
    set(0, "@markup.raw", { fg = c.c2, bg = c.c0 })
    set(0, "@markup.link", { fg = c.c4, underline = true })
    set(0, "@markup.link.label", { fg = c.c6 })
    set(0, "@markup.link.url", { fg = c.c4, italic = true })
    set(0, "@markup.list", { fg = c.c5 })
    set(0, "@markup.quote", { fg = c.c6, italic = true })

    -- render-markdown.nvim
    set(0, "RenderMarkdownH1", { fg = c.c5, bold = true })
    set(0, "RenderMarkdownH2", { fg = c.c4, bold = true })
    set(0, "RenderMarkdownH3", { fg = c.c2, bold = true })
    set(0, "RenderMarkdownH4", { fg = c.c3, bold = true })
    set(0, "RenderMarkdownH5", { fg = c.c6, bold = true })
    set(0, "RenderMarkdownH6", { fg = c.c1, bold = true })
    set(0, "RenderMarkdownH1Bg", { fg = c.c5, bg = c.c0, bold = true })
    set(0, "RenderMarkdownH2Bg", { fg = c.c4, bg = c.c0, bold = true })
    set(0, "RenderMarkdownH3Bg", { fg = c.c2, bg = c.c0, bold = true })
    set(0, "RenderMarkdownH4Bg", { fg = c.c3, bg = c.c0, bold = true })
    set(0, "RenderMarkdownH5Bg", { fg = c.c6, bg = c.c0, bold = true })
    set(0, "RenderMarkdownH6Bg", { fg = c.c1, bg = c.c0, bold = true })
    set(0, "RenderMarkdownCode", { bg = c.c0 })
    set(0, "RenderMarkdownCodeInline", { fg = c.c2, bg = c.c0 })
    set(0, "RenderMarkdownBullet", { fg = c.c5 })
    set(0, "RenderMarkdownQuote", { fg = c.c6, italic = true })
    set(0, "RenderMarkdownTableHead", { fg = c.c5, bold = true })
    set(0, "RenderMarkdownTableRow", { fg = c.c8 })
    set(0, "RenderMarkdownChecked", { fg = c.c2 })
    set(0, "RenderMarkdownUnchecked", { fg = c.c3 })

    -- Diagnostics
    set(0, "DiagnosticError", { fg = c.c1 })
    set(0, "DiagnosticWarn", { fg = c.c3 })
    set(0, "DiagnosticInfo", { fg = c.c4 })
    set(0, "DiagnosticHint", { fg = c.c2 })
    set(0, "DiagnosticVirtualTextError", { fg = c.c1, bg = c.c0 })
    set(0, "DiagnosticVirtualTextWarn", { fg = c.c3, bg = c.c0 })
    set(0, "DiagnosticVirtualTextInfo", { fg = c.c4, bg = c.c0 })
    set(0, "DiagnosticVirtualTextHint", { fg = c.c2, bg = c.c0 })
    set(0, "DiagnosticUnderlineError", { undercurl = true, sp = c.c1 })
    set(0, "DiagnosticUnderlineWarn", { undercurl = true, sp = c.c3 })
    set(0, "DiagnosticUnderlineInfo", { undercurl = true, sp = c.c4 })
    set(0, "DiagnosticUnderlineHint", { undercurl = true, sp = c.c2 })

    -- Telescope
    set(0, "TelescopeNormal", { fg = c.fg, bg = c.c0 })
    set(0, "TelescopeBorder", { fg = c.c5, bg = c.c0 })
    set(0, "TelescopePromptNormal", { fg = c.fg, bg = c.bg })
    set(0, "TelescopePromptBorder", { fg = c.c5, bg = c.bg })
    set(0, "TelescopePromptTitle", { fg = c.bg, bg = c.c5, bold = true })
    set(0, "TelescopePreviewTitle", { fg = c.bg, bg = c.c2, bold = true })
    set(0, "TelescopeResultsTitle", { fg = c.bg, bg = c.c4, bold = true })
    set(0, "TelescopeSelection", { fg = c.fg, bg = c.c8, bold = true })
    set(0, "TelescopeMatching", { fg = c.c3, bold = true })

    -- GitSigns
    set(0, "GitSignsAdd", { fg = c.c2 })
    set(0, "GitSignsChange", { fg = c.c3 })
    set(0, "GitSignsDelete", { fg = c.c1 })

    -- NvimTree
    set(0, "NvimTreeNormal", { fg = c.fg, bg = c.c0 })
    set(0, "NvimTreeEndOfBuffer", { fg = c.c0, bg = c.c0 })
    set(0, "NvimTreeRootFolder", { fg = c.c5, bold = true })
    set(0, "NvimTreeFolderName", { fg = c.c4 })
    set(0, "NvimTreeFolderIcon", { fg = c.c4 })
    set(0, "NvimTreeOpenedFolderName", { fg = c.c5, bold = true })
    set(0, "NvimTreeWinSeparator", { fg = c.c8, bg = c.c0 })

    -- BufferLine
    set(0, "BufferLineFill", { bg = c.c0 })
    set(0, "BufferLineBackground", { fg = c.c8, bg = c.c0 })
    set(0, "BufferLineBufferSelected", { fg = c.fg, bg = c.bg, bold = true })
    set(0, "BufferLineIndicatorSelected", { fg = c.c5, bg = c.bg })
    set(0, "BufferLineSeparator", { fg = c.c0, bg = c.c0 })
    set(0, "BufferLineSeparatorSelected", { fg = c.c0, bg = c.bg })

    -- Alpha Dashboard
    set(0, "AlphaHeader", { fg = c.c5, bold = true })
    set(0, "AlphaButton", { fg = c.fg })
    set(0, "AlphaButtonShortcut", { fg = c.c3, bold = true })
    set(0, "AlphaFooter", { fg = c.c8, italic = true })
end

function M.get_lualine_theme()
    local c = M.get_wal_colors()
    return {
        normal = {
            a = { fg = c.bg, bg = c.c5, gui = "bold" },
            b = { fg = c.fg, bg = c.c0 },
            c = { fg = c.fg, bg = c.bg },
        },
        insert = {
            a = { fg = c.bg, bg = c.c2, gui = "bold" },
            b = { fg = c.fg, bg = c.c0 },
            c = { fg = c.fg, bg = c.bg },
        },
        visual = {
            a = { fg = c.bg, bg = c.c3, gui = "bold" },
            b = { fg = c.fg, bg = c.c0 },
            c = { fg = c.fg, bg = c.bg },
        },
        replace = {
            a = { fg = c.bg, bg = c.c1, gui = "bold" },
            b = { fg = c.fg, bg = c.c0 },
            c = { fg = c.fg, bg = c.bg },
        },
        command = {
            a = { fg = c.bg, bg = c.c4, gui = "bold" },
            b = { fg = c.fg, bg = c.c0 },
            c = { fg = c.fg, bg = c.bg },
        },
        inactive = {
            a = { fg = c.c8, bg = c.c0 },
            b = { fg = c.c8, bg = c.c0 },
            c = { fg = c.c8, bg = c.bg },
        },
    }
end

M.apply()

-- Auto reload when pywal colors update
local group = vim.api.nvim_create_augroup("NyveruneWalReload", { clear = true })
vim.api.nvim_create_autocmd("Signal", {
    group = group,
    pattern = "SIGUSR1",
    callback = function()
        M.apply()
        local ok, lualine = pcall(require, "lualine")
        if ok and type(lualine.get_config) == "function" then
            local cfg = lualine.get_config()
            cfg.options.theme = M.get_lualine_theme()
            lualine.setup(cfg)
        end
    end,
})

return M
