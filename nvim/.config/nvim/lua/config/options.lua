local opt = vim.opt

-- General
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.swapfile = false
opt.completeopt = "menu,menuone,noselect"
opt.undofile = true
opt.confirm = true
opt.updatetime = 200
opt.timeoutlen = 300

-- Line numbers
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true

-- Tabs & Indentation
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.autoindent = true
opt.smartindent = true
opt.breakindent = true

-- Folding (start expanded)
opt.foldlevel = 99
opt.foldlevelstart = 99

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

-- UI & Appearance
opt.termguicolors = true
opt.wrap = false
opt.linebreak = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.splitright = true
opt.splitbelow = true
opt.pumheight = 10
opt.showmode = false
opt.winborder = "rounded"

-- Leader Key
vim.g.mapleader = " "
vim.g.maplocalleader = " "
