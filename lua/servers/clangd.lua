return function(capabilities)
    vim.lsp.config("clangd", {
        capabilities = capabilities,
        filetypes = { "c", "cpp", "h", "hpp" },
    })
end
