-- lua/linksaver/init.lua

local M = {}

-- 1. Define data file path
-- vim.fn.stdpath('data') returns Neovim's standard data directory, ensuring cross-platform compatibility
local DATA_PATH = vim.fn.stdpath("data") .. "/linksaver.json"

-- List to store links
local links = {}

--- Helper function: read link data file
local function load_links()
	local f = io.open(DATA_PATH, "r")
	if f then
		local content = f:read("*a")
		f:close()

		-- Try to parse JSON content
		local ok, data = pcall(vim.json.decode, content)
		if ok and type(data) == "table" then
			-- Ensure loaded data is a valid link list
			links = data
		else
			-- If parsing fails or data type is incorrect, initialize as empty table
			links = {}
		end
	else
		-- File doesn't exist, keep links empty
		links = {}
	end
end

--- Helper function: write links to data file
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

--- Validate if URL format starts with http:// or https://
local function is_valid_url(url)
	return url:match("^https?://") ~= nil
end

--- Save links
function M.save_links(new_links)
	local saved_count = 0
	for _, url in ipairs(new_links) do
		local trimmed_url = url:gsub("^%s*(.-)%s*$", "%1") -- Remove leading and trailing whitespace
		if is_valid_url(trimmed_url) then
			table.insert(links, trimmed_url)
			saved_count = saved_count + 1
		else
			print("Warning: Skipping invalid URL: " .. url)
		end
	end

	-- **Key change: if new links were successfully saved, write to file**
	if saved_count > 0 then
		save_links_to_file()
	end

	return saved_count
end

--- Display link list and provide interactive selection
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

-- **Initialization: immediately read links from file when module is loaded**
load_links()

return M
