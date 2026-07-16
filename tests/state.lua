local M = {}

local state = {
	---@type integer?
	winnr = nil,
	---@type integer?
	bufnr = nil,
	---@type string
	debug = "",
}

function M.get_bufnr()
	return assert(state.bufnr, "bufnr is currently not set")
end

function M.get_root()
	local parser = vim.treesitter.get_parser(state.bufnr)
	local tree = assert(parser, "failed to get TS parser for buffer"):parse()[1]
	return tree:root()
end

function M.get_debug()
	return state.debug .. "\n" .. M.pprint_node(state.tree) .. "\n"
end

function M.get_buf_text()
	return table.concat(vim.api.nvim_buf_get_lines(state.bufnr, 0, -1, false), "\n")
end

---Get the SExpr for the buffer.
function M.pprint_buf()
	local parser = vim.treesitter.get_parser(state.bufnr)
	local tree = assert(parser, "failed to get TS parser for buffer"):parse()[1]
	return M.pprint_node(tree:root())
end

---Split a string into lines.
---@param str string
---@return string[]
function string.lines(str)
	local result = {}

	for line in str:gmatch("[^\n]+") do
		result[#result + 1] = line
	end

	return result
end

---@param node TSNode
---@param depth integer
---@return string
local function _pprint(node, depth)
	local result = ""
	result = result .. "\n" .. string.rep(" ", depth * 2) .. "(" .. node:type()
	for child in node:iter_children() do
		if child:named() then
			result = result .. _pprint(child, depth + 1)
		end
	end

	result = result .. ")"

	return result
end

---Get the SExpr for the given node.
---@param node TSNode
---@return string
function M.pprint_node(node)
	return _pprint(node, 0)
end

---Get the SExpr for a given text without accessing the testing buffer.
---@param text string
---@param filetype string
---@return string
function M.pprint_text(text, filetype)
	local bufnr = vim.api.nvim_create_buf(false, true)
	vim.bo[bufnr].filetype = filetype
	vim.api.nvim_buf_set_lines(bufnr, 0, 0, false, text:lines())
	local parser = vim.treesitter.get_parser(bufnr)
	local tree = assert(parser, "failed to get TS parser for buffer"):parse()[1]
	local result = M.pprint_node(tree:root())
	vim.api.nvim_buf_delete(bufnr, { force = true })
	return result
end

function M.pre_case()
	state.winnr = vim.api.nvim_get_current_win()
	state.bufnr = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_win_set_buf(state.winnr, state.bufnr)
	vim.api.nvim_set_current_buf(state.bufnr)
	state.debug = ""
end

function M.post_case()
	vim.api.nvim_buf_delete(state.bufnr, { force = true })
	state.winnr = nil
	state.bufnr = nil
	state.root = nil
	state.debug = ""
end

---@param text string
---@param filetype string
function M.set_text(text, filetype)
	vim.bo[state.bufnr].filetype = filetype

	vim.api.nvim_buf_set_lines(state.bufnr, 0, 0, false, text:lines())
end

---@param pos [integer, integer]
function M.set_cursor(pos)
	vim.api.nvim_win_set_cursor(state.winnr, pos)
end

---@param text string
function M.debug(text)
	state.debug = state.debug .. text .. "\n"
end

return M
