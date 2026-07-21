local markdown = require("markup_tables.markdown")

local M = {}

function M.setup() end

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
