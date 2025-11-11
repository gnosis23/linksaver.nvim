-- lua/linksaver/init.lua

local M = {} -- M 代表模块 (Module)

-- 存储链接的列表
-- 实际上，为了持久化，你会需要将它写入一个文件 (比如 ~/.local/share/nvim/linksaver.txt)
-- 但为了简单起见，这里先在内存中操作。
local links = {}

--- 验证 URL 格式是否以 http:// 或 https:// 开头
--- @param url string 待验证的 URL 字符串
--- @return boolean
local function is_valid_url(url)
	return url:match("^https?://") ~= nil
end

--- 保存链接
--- @param new_links string[] 要保存的链接数组
--- @return number 成功保存的链接数量
function M.save_links(new_links)
	local saved_count = 0
	for _, url in ipairs(new_links) do
		local trimmed_url = url:gsub("^%s*(.-)%s*$", "%1") -- 去除首尾空格
		if is_valid_url(trimmed_url) then
			table.insert(links, trimmed_url)
			saved_count = saved_count + 1
		else
			-- 打印警告信息，用户在 Neovim 命令行可以看到
			print("Warning: Skipping invalid URL: " .. url)
		end
	end
	return saved_count
end

--- 在默认浏览器中打开链接
--- @param url string 待打开的链接
local function open_link_in_browser(url)
	local cmd = ""
	-- 简单的跨平台检测 (需要根据实际环境调整)
	if vim.fn.has("mac") == 1 then
		cmd = "open " .. url
	elseif vim.fn.has("win32") == 1 then
		cmd = "start " .. url
	else -- Linux, WSL, etc.
		cmd = "xdg-open " .. url
	end
	-- 使用 vim.cmd 来执行 shell 命令
	vim.cmd("silent !" .. cmd)
end

--- 显示链接列表并提供交互式选择
function M.list_links()
	if #links == 0 then
		print("No links saved.")
		return
	end

	-- 使用 'vim.ui.select' 或 'vim.api.nvim_open_win' 来创建弹窗
	-- 为了实现 hj/上下箭头/回车 交互，最简单的方式是使用 Neovim 内建的 `vim.ui.select`
	-- 或者使用如 `fzf.vim` 或 `telescope.nvim` 的 Picker，但这里尝试用纯 Neovim API 实现一个简单的列表。

	-- **简单的 UI 实现 (使用 vim.ui.select)**
	vim.ui.select(links, {
		prompt = "Select a link to open:",
		format = function(item)
			return item -- 保持原样显示链接
		end,
	}, function(selected_link, index)
		if selected_link then
			open_link_in_browser(selected_link)
		end
	end)

	-- 注意：`vim.ui.select` 默认支持箭头和回车。
	-- 如果需要实现 hj/上下箭头 和更复杂的自定义 UI，需要使用 `nvim_open_win` 配合设置 `keymap` 和 `autocmd`，会复杂很多。
	-- `vim.ui.select` 是最简单且满足基本需求的实现。
end

return M
