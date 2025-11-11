-- lua/linksaver/init.lua

local M = {}

-- 1. 定义数据文件路径
-- vim.fn.stdpath('data') 会返回 Neovim 标准的数据目录，保证跨平台兼容性
local DATA_PATH = vim.fn.stdpath("data") .. "/linksaver.json"

-- 存储链接的列表
local links = {}

--- 辅助函数：读取链接数据文件
local function load_links()
	local f = io.open(DATA_PATH, "r")
	if f then
		local content = f:read("*a")
		f:close()

		-- 尝试解析 JSON 内容
		local ok, data = pcall(vim.json.decode, content)
		if ok and type(data) == "table" then
			-- 确保加载的数据是有效的链接列表
			links = data
		else
			-- 如果解析失败或数据类型不正确，则初始化为空表
			links = {}
		end
	else
		-- 文件不存在，保持 links 为空
		links = {}
	end
end

--- 辅助函数：将 links 写入数据文件
local function save_links_to_file()
	local json_content = vim.json.encode(links)
	local f = io.open(DATA_PATH, "w")
	if f then
		f:write(json_content)
		f:close()
		return true
	else
		print("Error: Could not open file for writing: " .. DATA_PATH)
		return false
	end
end

--- 验证 URL 格式是否以 http:// 或 https:// 开头
local function is_valid_url(url)
	return url:match("^https?://") ~= nil
end

--- 保存链接
function M.save_links(new_links)
	local saved_count = 0
	for _, url in ipairs(new_links) do
		local trimmed_url = url:gsub("^%s*(.-)%s*$", "%1") -- 去除首尾空格
		if is_valid_url(trimmed_url) then
			table.insert(links, trimmed_url)
			saved_count = saved_count + 1
		else
			print("Warning: Skipping invalid URL: " .. url)
		end
	end

	-- **关键变化：如果成功保存了新链接，则写入文件**
	if saved_count > 0 then
		save_links_to_file()
	end

	return saved_count
end

--- 显示链接列表并提供交互式选择
local function open_link_in_browser(url)
	local cmd = ""
	if vim.fn.has("mac") == 1 then
		cmd = "open " .. url
	elseif vim.fn.has("win32") == 1 then
		cmd = "start " .. url
	else
		cmd = "xdg-open " .. url
	end
	vim.cmd("silent !" .. cmd)
end

function M.list_links()
	if #links == 0 then
		print("No links saved.")
		return
	end

	vim.ui.select(links, {
		prompt = "Select a link to open:",
		format = function(item)
			return item
		end,
	}, function(selected_link, index)
		if selected_link then
			open_link_in_browser(selected_link)
		end
	end)
end

-- **初始化：在模块加载时，立即读取文件中的链接**
load_links()

return M
