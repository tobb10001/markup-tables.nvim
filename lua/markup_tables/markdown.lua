local M = {}

local PRE = 1
local POST = 2

-- NOTE: Happy Path: For now we always assume that the table is rectangular.
-- We should probably check that beforehand though.

---@return integer, TSNode
local function prepare_buffer()
	local bufnr = vim.api.nvim_get_current_buf()
	local _ = vim.treesitter.get_parser(bufnr):parse()
	local node = assert(vim.treesitter.get_node(), "cursor not on a node?")
	return bufnr, node
end

---Find the table that the cursor is currently on.
---@param node TSNode The node that the cursor is currently on.
---@return TSNode
local function get_table(node)
	---@type TSNode?
	local table_ = node
	while table_ and table_:type() ~= "pipe_table" do
		table_ = table_:parent()
	end
	return assert(table_)
end

---Find the row that the cursor is currently on.
---@param node TSNode The node that the cursor is currently on.
---@return TSNode
local function get_line(node)
	---@type TSNode?
	local line = node
	while line and line:type() ~= "pipe_table_row" do
		line = line:parent()
	end

	return assert(line)
end

---Find the cell that the cursor is currently on.
---@param node TSNode The node that the cursor is currently on.
---@return TSNode
local function get_cell(node)
	local line = get_line(node)
	local cell = line:child_with_descendant(node)
	assert(cell, "couldn't find the cell that the cursor is on")
	assert(
		cell:type() == "pipe_table_cell",
		"the cursor appears to be on " .. cell:type() .. " instead of pipe_table_delimiter_cell"
	)
	return cell
end

---Find out the index of the given cell within the given line.
---@param cell TSNode
---@param line TSNode
---@return integer
local function get_cell_index(cell, line)
	local cell_index = 0
	for child in line:iter_children() do
		if child:type() == "pipe_table_cell" then
			cell_index = cell_index + 1
			if child:equal(cell) then
				break
			end
		end
	end
	return cell_index
end

---@param table_ TSNode
---@param index integer
---@return TSNode[]
local function get_cells_by_index(table_, index)
	---@type TSNode[]
	local cells = {}
	for child in table_:iter_children() do
		if child:type() == "pipe_table_row" or child:type() == "pipe_table_header" then
			local cell_counter = 0
			for child2 in child:iter_children() do
				if child2:type() == "pipe_table_cell" then
					cell_counter = cell_counter + 1
					if cell_counter == index then
						cells[#cells + 1] = child2
					end
				end
			end
		elseif child:type() == "pipe_table_delimiter_row" then
			-- For the delimiter, all cells are semantically identicall, so we can just put it whereever.
			for child2 in child:iter_children() do
				if child2:type() == "pipe_table_delimiter_cell" then
					cells[#cells + 1] = child2
					break
				end
			end
		end
	end
	return cells
end

---Add a line to the table, where offset defines the distance from
---the line that the cursor is currently on.
---@param direction integer
local function add_line(direction)
	local bufnr, node = prepare_buffer()

	local line = get_line(node)

	-- Build the new row to insert.
	local num_cells = line:named_child_count() -- Assuming that all named children are cells. Idk what else would be there.

	local new_line_str = "|"
	for i = 1, num_cells do
		new_line_str = new_line_str .. " cell" .. i .. " |"
	end

	-- Insert it.
	local row, _, _ = line:start()
	if direction == PRE then
	-- nothing
	elseif direction == POST then
		row = row + 1
	end
	vim.api.nvim_buf_set_lines(bufnr, row, row, false, { new_line_str })
end

function M.add_line_pre()
	add_line(PRE)
end

function M.add_line_post()
	add_line(POST)
end

---@param direction integer
local function add_column(direction)
	local bufnr, node = prepare_buffer()

	local table_ = get_table(node)
	local line = get_line(node)
	local cursor_cell = get_cell(node)
	local cell_index = get_cell_index(cursor_cell, line)
	local cells = get_cells_by_index(table_, cell_index)

	for i = #cells, 1, -1 do
		local cell = cells[i]

		--- The TS markdown grammar does not appear to be very consistent which characters are or are
		--- not part of the cell node. Therefore, based on observations, we sometimes do or do not
		--- insert delimiting pipes and spaces.

		local row, column, new_cell_text
		if direction == PRE then
			row, column, _ = cell:start()

			if cell:type() == "pipe_table_cell" then
				new_cell_text = "cell" .. i .. " | "
			else -- "pipe_table_delimiter_cell"
				new_cell_text = "--- | "
			end
		else
			row, column, _ = cell:end_()
			if cell:type() == "pipe_table_cell" then
				new_cell_text = "| cell" .. i .. " "
			else
				new_cell_text = " | ---"
			end
		end
		vim.api.nvim_buf_set_text(bufnr, row, column, row, column, { new_cell_text })
	end
end

function M.add_column_pre()
	add_column(PRE)
end

function M.add_column_post()
	add_column(POST)
end

function M.remove_line()
	-- NOTE: To be consistent, in the future we might wanna check if we're on a table.
	-- We do that in all other cases out of necessity, so the behaviour here might
	-- be surprising.
	local cursor_line = vim.api.nvim_win_get_cursor(0)[1]
	vim.api.nvim_buf_set_lines(0, cursor_line - 1, cursor_line, false, {})
end

function M.remove_column()
	local bufnr, node = prepare_buffer()

	local table_ = get_table(node)
	local cursor_line = get_line(node)
	local cursor_cell = get_cell(node)
	local cell_index = get_cell_index(cursor_cell, cursor_line)
	local cells = get_cells_by_index(table_, cell_index)

	local ranges = {}
	for _, cell in ipairs(cells) do
		local start_row, start_col, end_row, end_col = cell:range()
		if cell:type() == "pipe_table_cell" then
			start_col = start_col - 1
			end_col = end_col + 1
		else
			start_col = start_col - 1
			end_col = end_col + 2
		end
		ranges[#ranges + 1] = {
			start_row = start_row,
			start_col = start_col,
			end_row = end_row,
			end_col = end_col,
		}
	end

	for _, range in ipairs(ranges) do
		vim.api.nvim_buf_set_text(bufnr, range.start_row, range.start_col, range.end_row, range.end_col, { "" })
	end
end

return M
