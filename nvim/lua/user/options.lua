local options = {
	backup = false, -- creates a backup file
	swapfile = false, -- creates a swapfile
	clipboard = "unnamedplus", -- allows neovim to access the system clipboard
	cmdheight = 2, -- more space in the neovim command line for displaying messages
	completeopt = { "menuone", "noselect" }, -- mostly just for cmp
	conceallevel = 0, -- so that `` is visible in markdown files
	fileencoding = "utf-8", -- the encoding written to a file
	hlsearch = false, -- highlight all matches on previous search pattern
	incsearch = true, -- incremental search - shows the current search as you type
	ignorecase = true, -- ignore case in search patterns
	mouse = "a", -- allow the mouse to be used in neovim
	pumheight = 10, -- pop up menu height
	showmode = false, -- we don't need to see things like -- INSERT -- anymore
	showtabline = 2, -- always show tabs
	smartcase = true, -- smart case
	smartindent = true, -- make indenting smarter again
	splitbelow = true, -- force all horizontal splits to go below current window
	splitright = true, -- force all vertical splits to go to the right of current window
	colorcolumn = "80",
	timeoutlen = 1000, -- time to wait for a mapped sequence to complete (in milliseconds)
	undofile = true, -- enable persistent undo
	updatetime = 200, -- faster completion (4000ms default)
	writebackup = false, -- if a file is being edited by another program (or was written to file while editing with another program), it is not allowed to be edited
	expandtab = false, -- convert tabs to spaces
	shiftwidth = 4, -- the number of spaces inserted for each indentation
	tabstop = 4, -- insert 2 spaces for a tab
	softtabstop = 4,
	cursorline = true, -- highlight the current line
	number = true, -- set numbered lines
	relativenumber = true, -- set relative numbered lines
	numberwidth = 4, -- set number column width to 2 {default 4}
	signcolumn = "yes", -- always show the sign column, otherwise it would shift the text each time
	wrap = false, -- display lines as one long line
	scrolloff = 8, -- is one of my fav
	sidescrolloff = 8,
	guifont = "monospace:h17", -- the font used in graphical neovim applications
	foldmethod = "expr",
	foldexpr = "nvim_treesitter#foldexpr()",
	foldlevel = 99,
	foldenable = false,
}

-- disable netrw
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.g.health = { style = "float" }
vim.opt.winborder = { "╭", "─", "╮", "│", "╯", "─", "╰", "│" }

vim.opt.shortmess:append("c")

for k, v in pairs(options) do
	vim.opt[k] = v
end

-- Shared clipboard over SSH (via OSC 52)
if vim.env.SSH_CONNECTION ~= nil and vim.env.TERM ~= "xterm-rex" then
	vim.g.clipboard = {
		name = "OSC 52",
		copy = {
			["+"] = require("vim.ui.clipboard.osc52").copy("+"),
			["*"] = require("vim.ui.clipboard.osc52").copy("*"),
		},
		paste = {
			["+"] = require("vim.ui.clipboard.osc52").paste("+"),
			["*"] = require("vim.ui.clipboard.osc52").paste("*"),
		},
	}
elseif (vim.env.REX_BLOCK ~= nil or vim.env.TERM == "xterm-rex") and vim.fn.executable("pbcopy") == 0 then
	-- Rex panes on a remote host accept OSC 52 writes but never answer
	-- read-back queries, so a normal OSC 52 provider (or nvim's
	-- auto-detected one) hangs for ~10s on any paste. Mirror yanks instead,
	-- and paste from the system clipboard with the terminal's own paste
	-- (cmd-v in Rex). Skipped on macOS, where rex panes have pbcopy/pbpaste.
	-- REX_BLOCK identifies a Rex pane; TERM=xterm-rex also catches ssh
	-- sessions started from one (TERM is forwarded over ssh, REX_BLOCK is
	-- not).
	--
	-- TODO: undo this once Rex supports OSC 52 read-back (paste queries);
	-- the plain OSC 52 provider above can then be used in Rex panes too.
	vim.opt.clipboard = "" -- keep p/yank purely internal
	local termfeatures = vim.g.termfeatures or {}
	termfeatures.osc52 = false -- stop nvim probing for and using OSC 52
	vim.g.termfeatures = termfeatures
	vim.api.nvim_create_autocmd("TextYankPost", {
		callback = function()
			local event = vim.v.event
			if event.operator == "y" then
				require("vim.ui.clipboard.osc52").copy("+")(event.regcontents)
			end
		end,
	})
end

-- Autoreload files
vim.g.autoread = true
-- Triger `autoread` when files changes on disk
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
	pattern = "*",
	command = "if mode() !~ '\v(c|r.?|!|t)' && getcmdwintype() == '' | checktime | endif",
})

-- Notification after file change
vim.api.nvim_create_autocmd({ "FileChangedShellPost" }, {
	pattern = "*",
	command = "echohl WarningMsg | echo 'File changed on disk. Buffer reloaded.' | echohl None",
})

vim.cmd("set whichwrap+=<,>,[,],h,l")
vim.cmd([[set iskeyword+=-]])
