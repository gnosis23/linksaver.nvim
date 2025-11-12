-- plugin/linksaver.lua

-- Load the lua/linksaver/init.lua module
local linksaver = require("linksaver")

-- 1. Define the :SaveLinks command
-- - nargs='+' means the command accepts one or more arguments (i.e., links)
-- - complete='shellcmd' is a simple completion, not important but can be used
vim.api.nvim_create_user_command("SaveLinks", function(opts)
	-- opts.fargs is an array containing all arguments
	local saved_count = linksaver.save_links(opts.fargs)
	if saved_count > 0 then
		print(string.format("Successfully saved %d link(s).", saved_count))
	else
		print("No valid links were saved.")
	end
end, {
	nargs = "+",
	desc = "Save one or more URL links. Must start with http:// or https://",
})

-- 2. Define the :ListLinks command
-- - nargs=0 means it accepts no arguments
vim.api.nvim_create_user_command("ListLinks", function()
	linksaver.list_links()
end, {
	nargs = 0,
	desc = "Display a popup list of saved links to open.",
})
