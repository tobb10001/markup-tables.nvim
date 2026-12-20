local M = {}

---@class Cell
---@field node TSNode

---@class Table
---@field rows number
---@field columns number
---@field cells Cell[]
---@field grid number[][]
local Table = {}
Table.__index = Table

function Table.new()
	return setmetatable({
		rows = 0,
		columns = 0,
		cells = {},
		grid = {},
	}, Table)
end

---@param self Table
---@param rows number
---@param columns number
---@return Table
---Ensure that the table has at least this many rows and columns by extending the grid.
function Table._extend(self, rows, columns)
	while rows > self.rows do
		self.grid[#self.grid + 1] = {}
		self.rows = self.rows + 1
	end

	if columns > self.columns then
		self.columns = columns
	end

	return self
end

---@param self Table
---@param row number
---@param column number
---@param cell Cell
---Add a cell in the specified position.
function Table.add_cell(self, row, column, cell)
	self.cells[#self.cells + 1] = cell
	self:_extend(row, column)
	self.grid[row][column] = #self.cells
end

M.Table = Table

return M
