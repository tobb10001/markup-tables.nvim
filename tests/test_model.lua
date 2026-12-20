local new_set = MiniTest.new_set
local eq = MiniTest.expect.equality

local Table = require("markup_tables.model").Table

local T = new_set()

T["creates an empty table"] = function()
	local table = Table.new()

	eq(table.rows, 0)
	eq(table.columns, 0)
	eq(table.cells, {})
	eq(table.grid, {})
end

T["adds a cell and expands the grid"] = function()
	local table = Table.new()
	local first = { value = "first" }
	local second = { value = "second" }

	table:add_cell(1, 1, first)
	table:add_cell(2, 3, second)

	eq(table.rows, 2)
	eq(table.columns, 3)
	eq(table.cells, { first, second })
	eq(table.grid, {
		{ 1, nil, nil },
		{ nil, nil, 2 },
	})
end

T["adding another cell at a position replaces its grid index"] = function()
	local table = Table.new()
	local first = { value = "first" }
	local replacement = { value = "replacement" }

	table:add_cell(1, 1, first)
	table:add_cell(1, 1, replacement)

	eq(table.cells, { first, replacement })
	eq(table.grid, { { 2 } })
end

return T
