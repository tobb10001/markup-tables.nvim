local M = {}

---Add a line to the table, where offset defines the distance from
---the line that the cursor is currently on.
---@param offset integer
local function add_line(offset)
	local bufnr = vim.api.nvim_get_current_buf()
	local _ = vim.treesitter.get_parser(bufnr):parse()
	local node = vim.treesitter.get_node()

	if not node then
		vim.notify("Couldn't find Tree-Sitter node for the current cursor position.", vim.log.levels.ERROR)
		return
	end
	assert(node)

	-- Find the row that the cursor is currently on.
	---@type TSNode?
	local line = node
	while line and line:type() ~= "pipe_table_row" do
		line = line:parent()
	end

	if not line then
		vim.notify("The cursor does not appear to be on a table row.", vim.log.levels.ERROR)
		return
	end
	assert(line)

	-- Build the new row to insert.
	local num_cells = line:named_child_count() -- Assuming that all named children are cells. Idk what else would be there.

	local new_line_str = "|"
	for i = 1, num_cells do
		new_line_str = new_line_str .. " cell" .. i .. " |"
	end

	-- Insert it.
	local row, _, _ = line:start()
	vim.api.nvim_buf_set_lines(bufnr, row + offset, row + offset, false, { new_line_str })
end

function M.add_line_pre()
	add_line(0)
end

function M.add_line_post()
	add_line(1)
end

return M
