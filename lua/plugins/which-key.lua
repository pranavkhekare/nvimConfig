return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
        delay = 0,
        icons = {
            mappings = vim.g.have_nerd_font,
        },
        preset = "helix",
        spec = {
            { "<leader>o", group = "Org" },
            { "<leader>f", group = "Find" },
            { "<leader>p", group = "Project" },
            { "<leader>b", group = "Buffer" },
            { "<leader>t", group = "Tab" },
            { "<leader>g", group = "Get" },
            { "<leader>l", group = "LSP" }
        },
    },
}
