-- ↓ -------- Learn ✏️ -------- ↓ {{{
-- ↑ -------------------------- ↑ }}}
-- Load leaders before any plugins or custom filetype scripts.
vim.g.mapleader = vim.keycode("<space>")
vim.g.maplocalleader = "\\"
-- The single configuration entry point at lua/config/init.lua.
require("config")
vim.env.PATH = vim.env.PATH .. ":/usr/lib/jvm/java-21-openjdk-amd64/bin"
-- Footer
-- vim:foldmethod=marker:foldlevel=1
