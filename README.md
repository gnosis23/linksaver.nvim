# 🔗 LinkSaver.nvim

一个轻量级的 Neovim 插件，用于保存和管理 URL 链接，方便随时在默认浏览器中快速打开。

## ✨ 特性

- **链接验证**: 自动检查链接是否以 `http://` 或 `https://` 开头。
- **批量保存**: 支持一次性保存多个链接。
- **交互式列表**: 通过弹窗列表展示保存的链接，支持选择后快速打开。

## ⚙️ 安装

你可以使用你喜欢的 Neovim 插件管理器来安装 `linksaver.nvim`。

### 使用 [lazy.nvim](https://github.com/folke/lazy.nvim)

将以下配置添加到你的插件配置中：

```lua
-- init.lua 或 plugins.lua
{
  'gnosis23/linksaver.nvim',
  lazy = false,
}
```
