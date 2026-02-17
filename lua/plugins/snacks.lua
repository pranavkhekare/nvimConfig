return {
    "folke/snacks.nvim",
    ---@type snacks.Config
    opts = {
        picker = {},
        explorer = {}
    },
    keys = {
        -- find
        { "<leader>fR", function() Snacks.picker.files({layout = "ivy", cwd = vim.fn.expand("/")}) end, desc = "Find Files (Root)" },
        { "<leader>fh", function() Snacks.picker.files({layout = "ivy", cwd = vim.fn.expand("~")}) end, desc = "Find Home" },
        { "<leader>fp", function() Snacks.picker.files({layout = "ivy"}) end, desc = "Find Project" },
        { "<leader>fr", function() Snacks.picker.recent({layout = "ivy"}) end, desc = "Find Recent" },
        { "<leader>fc", function() Snacks.picker.commands({layout = "ivy"}) end, desc = "Find Commands" },

        -- project
        { "<leader>pg", function() Snacks.picker.grep({layout = "ivy"}) end, desc = "Project Grep" },

        -- explorer
        { "<leader>e", 
        function() 
            Snacks.explorer({
                hidden = true,
                ignored = true,
            }) 
        end,
        desc = "Explorer" },

        -- diagnostics
        { "<leader>bd", function() Snacks.picker.diagnostics_buffer() end, desc = "Buffer Diagnostics" },
        { "<leader>bl", function() Snacks.picker.buffers({layout = "ivy"}) end, desc = "Buffer List" },

        -- lsp
        { "<leader>gd", function() Snacks.picker.lsp_definitions() end, desc = "Get Definition" },
        { "<leader>gD", function() Snacks.picker.lsp_declarations() end, desc = "Get Declaration" },
        { "<leader>gr", function() Snacks.picker.lsp_references() end, nowait = true, desc = "Get References" },
        { "<leader>gI", function() Snacks.picker.lsp_implementations() end, desc = "Get Implementation" },
    },
}
