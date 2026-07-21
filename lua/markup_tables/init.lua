local markdown = require("markup_tables.markdown")

local M = {}

---@class MarkupTablesOptions
---@field default_keybinds boolean

---@type MarkupTablesOptions
local default_opts = {
	default_keybinds = true,
}

---@param opts MarkupTablesOptions
function M.setup(opts)
	---@type MarkupTablesOptions
	opts = vim.tbl_extend("force", opts, default_opts)

	if opts.default_keybinds then
		vim.keymap.set("n", "|k", M.add_line_pre, { desc = "Add line above" })
		vim.keymap.set("n", "|j", M.add_line_post, { desc = "Add line below" })
		vim.keymap.set("n", "|h", M.add_column_pre, { desc = "Add column left" })
		vim.keymap.set("n", "|l", M.add_column_post, { desc = "Add column right" })
		vim.keymap.set("n", "|-", M.remove_line, { desc = "Remove line" })
		vim.keymap.set("n", "||", M.remove_column, { desc = "Remove column" })
	end
end

---@param name string
---@return function?
local function run(name)
	local func = nil

	local bufnr = vim.api.nvim_get_current_buf()
	local ft = vim.bo[bufnr].filetype

	if ft == "markdown" then
		func = markdown[name]
	end

	if not func then
		vim.notify(
			"Function " .. name .. " does not exist for the current filetype " .. vim.inspect(ft) .. ".",
			vim.log.levels.ERROR
		)
		return
	end

	func()
end

M.add_column_pre = function()
	run("add_column_pre")
end

M.add_column_post = function()
	run("add_column_post")
end

M.add_line_pre = function()
	run("add_line_pre")
end

M.add_line_post = function()
	run("add_line_post")
end

M.remove_line = function()
	run("remove_line")
end

M.remove_column = function()
	run("remove_column")
end

return M
