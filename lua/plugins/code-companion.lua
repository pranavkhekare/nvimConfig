return {
	"olimorris/codecompanion.nvim",
	opts = {},
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-treesitter/nvim-treesitter",
	},
	config = function()
		require("codecompanion").setup({
			adapters = {
				mistral = function()
					return require("codecompanion.adapters").extend("mistral", {
						env = {
							api_key = function()
								local raw = vim.fn.system("secret-tool lookup service mistral-api-key")
								local key = (raw or ""):gsub("%s+$", "")
								if vim.v.shell_error ~= 0 or key == "" then
									vim.notify("Mistral API key not found via secret-tool", vim.log.levels.ERROR)
									return nil
								end
								return key
							end,
						},
					})
				end,
			},
		})
	end,
}
