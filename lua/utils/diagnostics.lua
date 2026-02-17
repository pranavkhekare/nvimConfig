local M = {}

M.setup = function()
    vim.diagnostic.config({
        severity_sort = true,
        float = {
            border = "rounded",
            source = "if_many"
        },
        underline = {severity = vim.diagnostic.severity.ERROR},

        -- virtual text or lines
        virtual_text = false,
        virtual_lines = true
    })
end

return M
