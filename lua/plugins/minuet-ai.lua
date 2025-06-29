return {
	"milanglacier/minuet-ai.nvim",
	dependencies = { "nvim-lua/plenary.nvim" },
	config = function()
		require("minuet").setup({
			provider = "codestral",
			provider_options = {
				codestral = {
					model = "codestral-latest",
					end_point = "https://codestral.mistral.ai/v1/fim/completions",
					api_key = function()
						local raw = vim.fn.system("secret-tool lookup api codestral")
						local key = (raw or ""):gsub("%s+$", "")
						if vim.v.shell_error ~= 0 or key == "" then
							vim.notify("Codestral API key not found via secret-tool", vim.log.levels.ERROR)
							return nil
						end
						return key
					end,
					stream = true,
				},
			},
			virtualtext = {
				auto_trigger_ft = { "python", "cpp", "lua", "json", "html", "yaml" },
				keymap = {
					accept = "<A-A>",
					accept_line = "<A-a>",
					accept_n_lines = "<A-z>",
					prev = "<A-[>",
					next = "<A-]>",
					dismiss = "<A-e>",
				},
			},
		})
	end,
}
