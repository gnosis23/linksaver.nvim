# 🔗 LinkSaver.nvim

A lightweight Neovim plugin for saving and managing URL links, allowing you to quickly open them in your default browser at any time.

## ✨ Features

- **Link Validation**: Automatically checks if links start with `http://` or `https://`.
- **Batch Saving**: Supports saving multiple links at once.
- **Interactive List**: Displays saved links in a popup list with quick opening support.

## ⚙️ Installation

You can install `linksaver.nvim` using your favorite Neovim plugin manager.

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

Add the following configuration to your plugin setup:

```lua
-- init.lua or plugins.lua
{
  'gnosis23/linksaver.nvim',
  lazy = false,
}
```
