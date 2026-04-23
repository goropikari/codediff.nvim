vim.env.VSCODE_DIFF_NO_AUTO_INSTALL = "1"

vim.opt.loadplugins = false
vim.opt.packpath = vim.env.VIMRUNTIME
vim.opt.runtimepath = vim.env.VIMRUNTIME
vim.opt.shadafile = "NONE"
vim.opt.swapfile = false
vim.cmd("filetype off")
vim.cmd("syntax off")

local source = debug.getinfo(1, "S").source:sub(2)
local script_dir = vim.fn.fnamemodify(source, ":p:h")
local plugin_root = vim.fn.fnamemodify(script_dir .. "/..", ":p")

vim.opt.runtimepath:append(plugin_root)
package.path = package.path .. ";" .. plugin_root .. "/lua/?.lua;" .. plugin_root .. "/lua/?/init.lua"

vim.cmd("runtime! plugin/codediff.lua plugin/vscode-diff.lua")

require("codediff").setup()
