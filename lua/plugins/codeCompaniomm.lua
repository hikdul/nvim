
return {
	"olimorris/codecompanion.nvim",
	lazy = false,  
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-treesitter/nvim-treesitter",
	},
	config = function()
		require("codecompanion").setup({

				adapters = {
				ollama_local = function()
				return require("codecompanion.adapters").extend("ollama", {
						env = {
						url = "http://172.26.10.140:11434",  -- IP de tu servidor Ubuntu
						},
						schema = {
						model = {
						default = "qwen2.5-coder:7b",
						},
						},
						})
				end,
				},

				strategies = {
				chat = {
				adapter = "ollama_local",
				},
				inline = {
					adapter = "ollama_local",
				},
				agent = {
					adapter = "ollama_local",
				},
				},

		})
	end,

		keys = {
			{ "<leader>cc", "<cmd>CodeCompanionChat Toggle<cr>",    desc = "Toggle chat IA",          mode = { "n", "v" } },
			{ "<leader>ca", "<cmd>CodeCompanionActions<cr>",        desc = "Acciones IA",             mode = { "n", "v" } },
			{ "<leader>ci", "<cmd>CodeCompanion<cr>",               desc = "Inline prompt",           mode = { "n", "v" } },
			{ "ga",         "<cmd>CodeCompanionChat Add<cr>",       desc = "Agregar selección al chat", mode = "v" },
		},
}
