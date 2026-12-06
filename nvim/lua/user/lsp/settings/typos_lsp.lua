vim.lsp.config("typos_lsp", {
	init_options = {
		diagnosticSeverity = "hint",
		config = vim.fn.expand("~/.config/typos/typos.toml"),
	},
})
