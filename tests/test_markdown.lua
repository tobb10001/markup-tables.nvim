local new_set = MiniTest.new_set
local expect, eq = MiniTest.expect, MiniTest.expect.equality

local state = require("tests.state")

local markup_tables = require("markup_tables")

local T = new_set({
	hooks = {
		pre_case = state.pre_case,
		post_case = state.post_case,
	},
})

T["parses"] = function()
	state.set_text(
		[[
| This | is  | a   | table. |
| ---- | --- | --- | ------ |
| This | is  | the | line.  |
]],
		"markdown"
	)

	eq(state.get_root():type(), "document", {
		fail_reason = state.get_debug,
	})
end

T["adds a line below"] = function()
	state.set_text(
		[[
| This | is  | a   | table. |
| ---- | --- | --- | ------ |
| This | is  | the | line.  |
]],
		"markdown"
	)

	state.set_cursor({ 3, 1 })

	markup_tables.add_line_post()

	local actual = state.get_buf_text()

	local expected = [[
| This | is  | a   | table. |
| ---- | --- | --- | ------ |
| This | is  | the | line.  |
| cell1 | cell2 | cell3 | cell4 |
]]

	eq(expected, actual)
end

T["deletes a line"] = function()
	state.set_text(
		[[
| This | is  | a       | table. |
| ---- | --- | ------- | ------ |
| This | is  | the     | line.  |
| This | is  | another | line . |
]],
		"markdown"
	)

	state.set_cursor({ 3, 1 })

	markup_tables.remove_line()

	local actual = state.get_buf_text()

	local expected = [[
| This | is  | a       | table. |
| ---- | --- | ------- | ------ |
| This | is  | another | line . |
]]

	eq(expected, actual)
end

T["adds a line above"] = function()
	state.set_text(
		[[
| This | is  | a   | table. |
| ---- | --- | --- | ------ |
| This | is  | the | line.  |
]],
		"markdown"
	)

	state.set_cursor({ 3, 1 })

	markup_tables.add_line_pre()

	local actual = state.get_buf_text()

	local expected = [[
| This | is  | a   | table. |
| ---- | --- | --- | ------ |
| cell1 | cell2 | cell3 | cell4 |
| This | is  | the | line.  |
]]

	eq(expected, actual)
end

T["adds a column left"] = function()
	state.set_text(
		[[
| This | is  | a   | table. |
| ---- | --- | --- | ------ |
| This | is  | the | line.  |
]],
		"markdown"
	)

	state.set_cursor({ 3, 10 })

	markup_tables.add_column_pre()

	local actual = state.get_buf_text()

	local expected = [[
| This | cell1 | is  | a   | table. |
| --- | ---- | --- | --- | ------ |
| This | cell3 | is  | the | line.  |
]]

	eq(expected, actual)
end

T["adds a column right"] = function()
	state.set_text(
		[[
| This | is  | a   | table. |
| ---- | --- | --- | ------ |
| This | is  | the | line.  |
]],
		"markdown"
	)

	state.set_cursor({ 3, 10 })

	markup_tables.add_column_post()

	local actual = state.get_buf_text()

	local expected = [[
| This | is  | cell1 | a   | table. |
| ---- | --- | --- | --- | ------ |
| This | is  | cell3 | the | line.  |
]]

	eq(expected, actual)
end

T["deletes a column"] = function()
	state.set_text(
		[[
| This | is  | a   | table. |
| ---- | --- | --- | ------ |
| This | is  | the | line.  |
]],
		"markdown"
	)

	state.set_cursor({ 3, 10 })

	markup_tables.remove_column()

	local actual = state.get_buf_text()

	local expected = [[
| This | a   | table. |
| --- | --- | ------ |
| This | the | line.  |
]]

	eq(expected, actual)
end

return T
