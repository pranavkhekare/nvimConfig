local capabilities = require("blink.cmp").get_lsp_capabilities()
require("servers.lua_ls")(capabilities)

vim.lsp.enable({
    "lua_ls",
    "ty",
    "clangd",
    "cmake"
})
