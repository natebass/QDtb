--- File tree plugin.
--- Netrw as a sidebar file tree.
--- @module "plugins.file_tree"
local M = {}

-- Netrw Sidebar Settings
vim.g.netrw_banner = 0         -- Hide the top banner
vim.g.netrw_liststyle = 3      -- Tree view style
vim.g.netrw_winsize = 25       -- Set sidebar width (25%)
vim.g.netrw_browse_split = 4   -- Open files in the previously used window
vim.g.netrw_altv = 1           -- Split right
vim.g.netrw_keepdir = 0        -- Keep directory synced

vim.opt.mouse = "a"

-- Returns byte length of the tree-drawing prefix (spaces/│├└─) before the
-- actual filename, used as a rough "indentation depth" for a netrw line.
local function netrw_prefix_len(line)
  local idx = line:find("[%w%._%-~]")
  return idx and (idx - 1) or #line
end

local function netrw_is_dir(line)
  local trimmed = line:gsub("%s+$", "")
  return trimmed:sub(-1) == "/"
end

-- Whether the directory on the current line is already expanded, i.e. the
-- next line exists and is indented deeper than the current line.
local function netrw_already_expanded(cur_indent)
  local next_line = vim.fn.getline(vim.fn.line(".") + 1)
  return next_line ~= "" and netrw_prefix_len(next_line) > cur_indent
end

-- Netrw-only setup: cursor position, single-click nav, h/l expand-collapse
vim.api.nvim_create_autocmd("FileType", {
  pattern = "netrw",
  callback = function(args)
    -- Position cursor 2 lines down past ./ and ../, but only on the buffer's
    -- initial open — netrw re-fires FileType on refresh (e.g. every expand),
    -- and re-running this every time is what was yanking the cursor back
    -- to line 3 whenever you expanded a folder.
    if not vim.b[args.buf].file_tree_cursor_set then
      vim.b[args.buf].file_tree_cursor_set = true
      vim.schedule(function()
        local line_count = vim.api.nvim_buf_line_count(args.buf)
        if line_count >= 3 then
          vim.api.nvim_win_set_cursor(0, { 3, 0 })
        end
      end)
    end

    -- Single-click to open: let the real click land (no-remap),
    -- then feed <CR> through netrw's own mapping (remap) to trigger it.
    vim.keymap.set("n", "<LeftMouse>", function()
      vim.fn.feedkeys(vim.api.nvim_replace_termcodes("<LeftMouse>", true, true, true), "n")
      vim.fn.feedkeys(vim.api.nvim_replace_termcodes("<CR>", true, true, true), "m")
    end, { buffer = args.buf, silent = true, desc = "Single-click to open in netrw" })

    -- l: expand folder and step into it (land on first child); open file as normal
    vim.keymap.set("n", "l", function()
      local line = vim.fn.getline "."
      if not netrw_is_dir(line) then
        vim.cmd "normal \r"
        return
      end
      local cur_indent = netrw_prefix_len(line)
      if netrw_already_expanded(cur_indent) then
        vim.cmd "normal! j"
      else
        vim.cmd "normal \r" -- expand (runs netrw's own <CR> mapping, synchronously)
        vim.cmd "normal! j"
      end
    end, { buffer = args.buf, silent = true, desc = "Expand folder / step into it" })

    -- h: collapse an open folder in place; otherwise jump to the parent folder
    vim.keymap.set("n", "h", function()
      local line = vim.fn.getline "."
      local cur_indent = netrw_prefix_len(line)

      if netrw_is_dir(line) and netrw_already_expanded(cur_indent) then
        vim.cmd "normal \r" -- collapse
        return
      end

      if cur_indent == 0 then
        vim.cmd "normal -" -- already at top level: go up a directory
        return
      end

      local lnum = vim.fn.line "."
      while lnum > 1 do
        lnum = lnum - 1
        local candidate = vim.fn.getline(lnum)
        if netrw_is_dir(candidate) and netrw_prefix_len(candidate) < cur_indent then
          vim.api.nvim_win_set_cursor(0, { lnum, 0 })
          return
        end
      end
    end, { buffer = args.buf, silent = true, desc = "Collapse folder / go to parent" })
  end,
})

-- Toggle Sidebar Keymap
vim.keymap.set("n", "<leader>n", function()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == "netrw" then
      vim.api.nvim_win_close(win, true)
      return
    end
  end
  vim.cmd("topleft Lexplore")
end, { silent = true, desc = "Toggle netrw sidebar" })

return M