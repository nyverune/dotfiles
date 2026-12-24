local M = {}

local state = {
    buf = nil,
    win = nil,
}

local function get_win_config()
    local width = math.max(1, math.floor(vim.o.columns * 0.85))
    local height = math.max(1, math.floor(vim.o.lines * 0.80))
    local row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1)
    local col = math.max(0, math.floor((vim.o.columns - width) / 2))

    return {
        relative = "editor",
        width = width,
        height = height,
        row = row,
        col = col,
        style = "minimal",
        border = "rounded",
        title = "   Terminal ",
        title_pos = "center",
    }
end

local function is_valid_win(win)
    return win ~= nil and vim.api.nvim_win_is_valid(win)
end

local function is_valid_buf(buf)
    return buf ~= nil and vim.api.nvim_buf_is_valid(buf)
end

function M.close()
    if is_valid_win(state.win) then
        vim.api.nvim_win_hide(state.win)
        state.win = nil
    end
end

function M.open()
    local needs_shell = false

    if not is_valid_buf(state.buf) then
        state.buf = vim.api.nvim_create_buf(false, false)
        vim.bo[state.buf].bufhidden = "hide"
        vim.bo[state.buf].swapfile = false
        needs_shell = true
    elseif vim.bo[state.buf].buftype ~= "terminal" then
        needs_shell = true
    end

    state.win = vim.api.nvim_open_win(state.buf, true, get_win_config())
    vim.wo[state.win].winhl = "Normal:NormalFloat,FloatBorder:FloatBorder,FloatTitle:FloatTitle"

    if needs_shell then
        vim.fn.jobstart(vim.o.shell, { term = true })
        vim.bo[state.buf].buflisted = false
        vim.bo[state.buf].bufhidden = "hide"

        vim.keymap.set("n", "q", M.close, { buffer = state.buf, desc = "Hide floating terminal" })
        vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { buffer = state.buf, desc = "Exit terminal mode" })

        vim.api.nvim_create_autocmd("TermClose", {
            buffer = state.buf,
            once = true,
            callback = function()
                local buf = state.buf
                if is_valid_win(state.win) then
                    vim.api.nvim_win_close(state.win, true)
                end
                state.win = nil
                state.buf = nil
                if is_valid_buf(buf) then
                    vim.schedule(function()
                        if is_valid_buf(buf) then
                            vim.api.nvim_buf_delete(buf, { force = true })
                        end
                    end)
                end
            end,
        })
    end

    vim.cmd.startinsert()
end

function M.toggle()
    if is_valid_win(state.win) then
        M.close()
    else
        M.open()
    end
end

-- Keep floating terminal centered and sized when Neovim resizes
vim.api.nvim_create_autocmd("VimResized", {
    group = vim.api.nvim_create_augroup("NyveruneFloatTerminal", { clear = true }),
    callback = function()
        if is_valid_win(state.win) then
            vim.api.nvim_win_set_config(state.win, get_win_config())
        end
    end,
})

vim.api.nvim_create_user_command("FloatTerm", M.toggle, {
    desc = "Toggle floating terminal",
})

return M
