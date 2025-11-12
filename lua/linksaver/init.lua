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

--- Create a buffer for displaying links with delete functionality
local function create_links_buffer()
	local buf = vim.api.nvim_create_buf(false, true)

	-- Set buffer options
	vim.api.nvim_set_option_value("modifiable", true, { buf = buf })
	vim.api.nvim_set_option_value("filetype", "text", { buf = buf })

	-- Create content with line numbers
	local lines = {}
	table.insert(lines, "Saved Links (Press Enter to open, 'x' to delete, 'q' to quit):")
	table.insert(lines, "")
	for i, link in ipairs(links) do
		table.insert(lines, i .. ". " .. link)
	end

	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

	-- Set up key mappings
	vim.api.nvim_buf_set_keymap(buf, "n", "q", "", {
		callback = function()
			vim.api.nvim_buf_delete(buf, { force = true })
		end,
		desc = "Quit links buffer",
	})

	vim.api.nvim_buf_set_keymap(buf, "n", "<CR>", "", {
		callback = function()
			local line_num = vim.api.nvim_win_get_cursor(0)[1]
			if line_num >= 3 and line_num <= #links + 2 then
				local link = links[line_num - 2]
				open_link_in_browser(link)
			end
		end,
		desc = "Open selected link",
	})

	vim.api.nvim_buf_set_keymap(buf, "n", "x", "", {
		callback = function()
			local line_num = vim.api.nvim_win_get_cursor(0)[1]
			if line_num >= 3 and line_num <= #links + 2 then
				local link_index = line_num - 2
				local link = links[link_index]

				vim.ui.select({ "Yes", "No" }, {
					prompt = "Delete this link: " .. link,
				}, function(choice)
					if choice == "Yes" then
						table.remove(links, link_index)
						save_links_to_file()
						print("Link deleted: " .. link)
						-- Refresh the buffer
						create_links_buffer()
						vim.api.nvim_win_set_buf(0, buf)
					end
				end)
			end
		end,
		desc = "Delete selected link",
	})

	-- Make buffer read-only after setup
	vim.api.nvim_set_option_value("modifiable", false, { buf = buf })

	return buf
end

function M.list_links()
	if #links == 0 then
		print("No links saved.")
		return
	end

	-- Create buffer in a new window
	vim.cmd("split")
	local buf = create_links_buffer()
	vim.api.nvim_win_set_buf(0, buf)
end

-- **Initialization: immediately read links from file when module is loaded**
load_links()

return M
