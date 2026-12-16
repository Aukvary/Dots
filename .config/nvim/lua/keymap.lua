local km_set = vim.keymap.set

local opts = { noremap = true, silent = true }
vim.keymap.set("i", "<C-j>", "<Down>", opts)
vim.keymap.set("i", "<C-k>", "<Up>", opts)
vim.keymap.set("i", "<C-h>", "<Left>", opts)
vim.keymap.set("i", "<C-l>", "<Right>", opts)

km_set("n", "<leader>db", "<Cmd>DBUIToggle<CR>")
km_set("n", "<leader>df", "<Cmd>DBUIFindBuffer<CR>")
km_set("n", "<leader>da", "<Cmd>DBUIAddConnection<CR>")

km_set("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "LSP Code Action" })

km_set("n", "<leader>ds", function()
	if vim.b.dbui_db_key_name == nil then
		vim.notify("Работает только в query-буфере db_ui", vim.log.levels.WARN)
		return
	end
	local save_loc = vim.g.db_ui_save_location
	if not save_loc or save_loc == "" then
		vim.notify("g:db_ui_save_location не задан", vim.log.levels.ERROR)
		return
	end
	local conn = vim.b.dbui_db_key_name:match("^(.*)_[%w]+$") or ""
	local dir = vim.fn.fnamemodify(save_loc, ":p") .. "/" .. conn
	local name = vim.fn.input("Save as: ")
	if name == "" then
		return
	end
	if not name:find("%.sql$", 1, true) then
		name = name .. ".sql"
	end
	vim.fn.mkdir(dir, "p")
	local full = dir .. "/" .. name
	vim.cmd("silent! w " .. vim.fn.fnameescape(full))
	vim.notify(
		"Запрос сохранён: " .. full .. " (обновите DBUI: R в drawer)",
		vim.log.levels.INFO
	)
end, { desc = "Сохранить запрос (dadbod)" })

km_set("n", "<leader>rq", "<Cmd>%DB<CR>")
km_set("n", "<leader>r", "<Plug>(db-execute-op)")
km_set("v", "<leader>r", "<Plug>(db-execute)")

km_set("n", "<leader>fS", function()
	require("conform").format({ async = true, lsp_fallback = true })
end)

vim.keymap.set("n", "[d", function()
	vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Прыжок к предыдущей ошибке" })

vim.keymap.set("n", "]d", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Прыжок к следующей ошибке" })
vim.keymap.set("n", "<leader>o", vim.diagnostic.setloclist)

km_set("n", "<Esc>", "<cmd>nohlsearch<CR>")

km_set("n", "<leader>e", "<Cmd>Neotree focus<CR>")
km_set("n", "<leader>E", "<Cmd>Neotree close<CR>")
km_set("n", "<leader>u", "<Cmd>UndotreeToggle<CR>")

km_set("n", "<leader>s", "<Cmd>w<CR>")
km_set("n", "<leader>q", "<Cmd>q<CR>")

km_set("n", "<M-v>", "<C-v>")
local fzf = require("fzf-lua")

km_set("n", "<leader><leader>", fzf.files)
km_set("n", "<leader>fg", fzf.live_grep)
km_set("n", "<leader>fb", fzf.buffers)
km_set("n", "<leader>fh", fzf.help_tags)
km_set("n", "<leader>fs", fzf.git_status)
km_set("n", "<leader>fr", fzf.oldfiles)

local gs = require("gitsigns")

km_set("n", "]c", function()
	if vim.wo.diff then
		return "]c"
	end
	vim.schedule(function()
		gs.next_hunk()
	end)
	return "<Ignore>"
end, { expr = true })

km_set("n", "[c", function()
	if vim.wo.diff then
		return "[c"
	end
	vim.schedule(function()
		gs.prev_hunk()
	end)
	return "<Ignore>"
end, { expr = true })

km_set("n", "<leader>hs", gs.stage_hunk)
km_set("n", "<leader>hr", gs.reset_hunk)
km_set("n", "<leader>hS", gs.stage_buffer)
km_set("n", "<leader>hu", gs.undo_stage_hunk)
km_set("n", "<leader>hR", gs.reset_buffer)
km_set("n", "<leader>hp", gs.preview_hunk)
km_set("n", "<leader>hb", function()
	gs.blame_line({ full = true })
end)
km_set("n", "<leader>hd", gs.diffthis)

km_set("n", "<leader>cm", "<Cmd>Mason<CR>")

km_set("n", "gd", vim.lsp.buf.definition, opts)
km_set("n", "gi", vim.lsp.buf.implementation, opts)
km_set("n", "ga", fzf.lsp_references, opts)
km_set("n", "K", vim.lsp.buf.hover, opts)
km_set("n", "<leader>fo", vim.lsp.buf.format, opts)

-- lazygit
km_set("n", "<leader>gg", "<Cmd>LazyGit<CR>", { desc = "Lazygit" })
km_set("n", "<leader>gL", "<Cmd>LazyGitFilterCurrentFile<CR>", { desc = "Lazygit: история файла" })

km_set("n", "<C-j>", "<Cmd>resize +2<CR>", { desc = "Окно выше" })
km_set("n", "<C-k>", "<Cmd>resize -2<CR>", { desc = "Окно ниже" })
km_set("n", "<C-h>", "<Cmd>vertical resize -2<CR>", { desc = "Окно уже" })
km_set("n", "<C-l>", "<Cmd>vertical resize +2<CR>", { desc = "Окно шире" })
