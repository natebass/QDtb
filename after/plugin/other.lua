-- Local plugins and configuration {{{
-- neovim
vim.cmd.packadd("plenary.nvim")
vim.cmd.packadd("telescope.nvim")
require("plugins.QDtb.package_json")
require("plugins.QDtb.autosave")
require("plugins.QDtb.window_title")
require("plugins.QDtb.file_tree")
require("plugins.code_style")
require("plugins.session_manager")
-- require("focus").setup()
require("plugins.fold_this").setup({
	-- Options routed to fold_this.lua
	core = {
		default_level = 99,
		enable_keymap = true,
	},
	-- Options routed to fold_navigation.lua
	navigation = {
		enable_keymaps = true,
		next_key = "zj",
		prev_key = "zk",
		center_on_jump = true,
	},
})
require("telescope").setup({
	defaults = {
		mappings = {
			i = { ["<Esc>"] = require("telescope.actions").close },
		},
	},
	vimgrep_arguments = {
		"rg",
		"--color=never",
		"--no-heading",
		"--with-filename",
		"--line-number",
		"--column",
		"--smart-case",
		"--glob=!node_modules/**",
		"--glob=!.next/**",
		"--glob=!out/**",
	},

	file_ignore_patterns = {
		"node_modules/",
		"%.next/",
		"out/",
	},
})
local pj = require("plugins.QDtb.package_json")
vim.keymap.set("n", "<leader>z", pj.check_npm_project, { desc = "Check if NPM project." })
require('leap').setup({})
-- vim.keymap.set({ "n", "x", "o" }, "S", "<plug>(leap-backward)")
-- vim.keymap.set({ "n", "x", "o" }, "gs", "<plug>(leap-from-window)")
-- vim.keymap.set({ "n", "x", "o" }, "gS", "<plug>(leap)")
-- See `:h leap-mappings`, `:h leap.visit-mappings` for more.

-- Jump
vim.keymap.set({ 'n', 'x', 'o' }, 's',  '<Plug>(leap)')
vim.keymap.set('n',               'S',  '<Plug>(leap-from-window)')

-- Visit (jump - operate - jump back)
vim.keymap.set({ 'n', 'x', 'o' }, 'gs', '<Plug>(leap-visit)')
vim.keymap.set({ 'x', 'o' },      'ar', '<Plug>(leap-visit-text-object)')
vim.keymap.set({ 'x', 'o' },      'ir', '<Plug>(leap-visit-inner-text-object)')

vim.keymap.set('o', 'rr', function()  -- "visit line" shortcut
  return (vim.v.count == 0 and '1' or '') .. '<Plug>(leap-visit)'
end, { expr = true })

vim.api.nvim_create_autocmd('User', {  -- automatic paste on return
  pattern = 'VisitDone',
  group = vim.api.nvim_create_augroup('Visit', {}),
  callback = function(event)
    if
      (event.data.mode:match('^[vV\22]') or (vim.v.operator == 'y'))
      and event.data.register == '"'
    then
      vim.cmd('normal! p')
    end
  end,
})

-- Treeselect
vim.keymap.set({ 'x', 'o' }, 'an', function()
  require('leap.treesitter').select {
    opts = require('leap.user').with_traversal_keys('n', 'N')
  }
end)




local function show_messages_in_buffer()
  local messages = vim.fn.execute("messages")
  local lines = vim.split(messages, "\n")

  -- Create an unlisted scratch buffer
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

  -- Set buffer options
  vim.bo[buf].filetype = "messages"
  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"

  -- Open in a split window
  vim.cmd("split")
  vim.api.nvim_win_set_buf(0, buf)
end

-- Keymap: Press <leader>om to open messages in a split buffer
vim.keymap.set("n", "<leader>O", show_messages_in_buffer, { desc = "Open messages in buffer" })
-- }}}
-- Footer
-- vim:foldmethod=marker:foldlevel=1
