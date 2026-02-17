return {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    event = {"BufReadPre", "BufNewFile"},
    opts = {
        ensure_installed = {
            "lua",
            "luadoc",
            "bash",
            "python",
            "c",
            "cpp",
            "html",
        },
        -- Auto install
        auto_install = true,
        highlight = {
            enable = true,
            additional_vim_regex_highlighting = { "ruby" },
        },
        indent = {
            enable = true,
            disable = {
                "ruby"
            },
        },
    },
}
