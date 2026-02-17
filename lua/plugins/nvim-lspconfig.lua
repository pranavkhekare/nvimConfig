return {
    'neovim/nvim-lspconfig',
    lazy = false,
    dependencies = {
        { 'mason-org/mason.nvim',                      opts = {} },
        { 'WhoIsSethDaniel/mason-tool-installer.nvim', opts = {} },
        { 'j-hui/fidget.nvim',                         opts = {} },
        { 'saghen/blink.cmp',                          opts = {} },
    },
    config = function()
        require("utils.diagnostics").setup()
        require("servers")

        local ensure_installed = {}
        vim.list_extend(ensure_installed, {
            "ty",
            "clangd",
        })

        require("mason-tool-installer").setup({ ensure_installed = ensure_installed })
    end,
}
