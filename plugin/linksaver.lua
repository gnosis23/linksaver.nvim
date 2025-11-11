-- plugin/linksaver.lua

-- 加载 lua/linksaver/init.lua 模块
local linksaver = require("linksaver")

-- 1. 定义 :SaveLinks 命令
-- - nargs='+' 表示命令接受一个或多个参数 (即链接)
-- - complete='shellcmd' 是一个简单的补全，不重要，但可以有
vim.api.nvim_create_user_command("SaveLinks", function(opts)
	-- opts.fargs 是一个包含所有参数的数组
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

-- 2. 定义 :ListLinks 命令
-- - nargs=0 表示不接受任何参数
vim.api.nvim_create_user_command("ListLinks", function()
	linksaver.list_links()
end, {
	nargs = 0,
	desc = "Display a popup list of saved links to open.",
})
