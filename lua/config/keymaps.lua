-- Jumping
vim.keymap.set("n", "n", "nzzzv", { desc = "Next search result (centered)" })
vim.keymap.set("n", "p", "pzzzv", { desc = "Previous search result (centered)" })
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })

-- window
vim.keymap.set("n", "C-h", "<C-W>h", { desc = "Move to left" })
vim.keymap.set("n", "C-l", "<C-W>l", { desc = "Move to right" })
vim.keymap.set("n", "C-j", "<C-W>j", { desc = "Move to down" })
vim.keymap.set("n", "C-k", "<C-W>k", { desc = "Move to up" })

-- buffer
vim.keymap.set("n", "<leader>bn", "<Cmd>bnext<CR>", { desc = "Buffer Next" })
vim.keymap.set("n", "<leader>bp", "<Cmd>bprevious<CR>", { desc = "Buffer Previous" })

-- tabs
vim.keymap.set("n", "<leader>tp", "<Cmd>tabprevious<CR>", { desc = "Tab Previous" })
vim.keymap.set("n", "<leader>tn", "<Cmd>tabnext<CR>", { desc = "Tab Next" })
vim.keymap.set("n", "<leader>to", "<Cmd>tabnew<CR>", { desc = "Tab Open" })

-- resize
vim.keymap.set("n", "<C-Up>", "<Cmd>resize +2<CR>", { desc = "Tab Open" })
vim.keymap.set("n", "<C-Down>", "<Cmd>resize -2<CR>", { desc = "Tab Open" })
vim.keymap.set("n", "<C-Right>", "<Cmd>vertical resize -2<CR>", { desc = "Decrease window width" })
vim.keymap.set("n", "<C-Left>", "<Cmd>vertical resize +2<CR>", { desc = "Increase window width" })

-- indent
vim.keymap.set("v", "<", "<gv", { desc = "Indent left and reselect" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent right and reselect" })

-- Oil directory
vim.keymap.set("n", "<leader>/", "<CMD>Oil<CR>", { desc = "Oil" })

-- diagnostics
vim.keymap.set("n", "<leader>gE", vim.diagnostic.setloclist, { desc = "Get diagnostics" })

-- lsp
vim.keymap.set("n", "K", function()
    vim.lsp.buf.hover({ border = "rounded" })
end, { desc = "Hover" })

vim.keymap.set("n", "<leader>lr", vim.lsp.buf.rename, { desc = "LSP Rename" })
