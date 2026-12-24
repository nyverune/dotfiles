-- Auto-create missing parent directories when saving a file
vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup("NyveruneAutoCreateDir", { clear = true }),
    callback = function(event)
        if event.match == "" or event.match:match("^%w%w+:[\\/][\\/]") then
            return
        end
        if vim.bo[event.buf].buftype ~= "" then
            return
        end
        local file = vim.uv.fs_realpath(event.match) or event.match
        vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
    end,
})
