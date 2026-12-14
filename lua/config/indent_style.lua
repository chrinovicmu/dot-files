-- indent_style.lua
-- Switches indentation style for ONE buffer (the file you're editing),
-- leaving your global, tab-based defaults untouched.

local M = {}

-- Apply a style to a buffer. vim.bo[buf] = "buffer-local option",
-- vim.go = "global option", i.e. whatever your init.lua configured.
local function apply(buf, style)
  local o = vim.bo[buf]
  if style == "llvm" then
    o.expandtab = true -- the Tab key and auto-indent produce spaces
    o.shiftwidth = 2 -- one indent level = 2 columns
    o.softtabstop = 2 -- Tab/Backspace move by 2 columns
    o.tabstop = 2 -- display width of any stray tab character
    -- cinoptions tunes C/C++ auto-indent to look like LLVM code:
    --   :0   'case' labels line up with their 'switch'
    --   g0   'public:' / 'private:' line up with 'class'
    --   N-s  namespace bodies are not indented
    --   (0   wrapped arguments align after the open parenthesis
    o.cinoptions = ":0,g0,N-s,(0"
  else
    -- "tabs": copy your own global defaults back into this buffer,
    -- so this file never needs to know what your preferred width is.
    o.expandtab = vim.go.expandtab
    o.shiftwidth = vim.go.shiftwidth
    o.softtabstop = vim.go.softtabstop
    o.tabstop = vim.go.tabstop
    o.cinoptions = vim.go.cinoptions
  end
end

-- Rewrite the LEADING whitespace of every line from the old style to the
-- new one. Text after the indentation (including tabs inside string
-- literals) is never touched.
local function convert(buf, style)
  -- Remember how the file is indented NOW, before changing settings.
  -- shiftwidth() resolves the special value 0 to the tabstop width.
  local old_sw, old_ts = vim.fn.shiftwidth(), vim.bo[buf].tabstop
  apply(buf, style)
  local new_sw, new_ts = vim.fn.shiftwidth(), vim.bo[buf].tabstop

  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  for i, line in ipairs(lines) do
    -- Split the line into its indentation and everything else.
    local ws, rest = line:match("^([ \t]*)(.*)$")

    -- Step 1: measure the indentation in screen columns. A tab jumps to
    -- the next multiple of tabstop; a space advances by one.
    local col = 0
    for ch in ws:gmatch(".") do
      col = col + (ch == "\t" and (old_ts - col % old_ts) or 1)
    end

    -- Step 2: turn columns into indent levels, keeping any leftover
    -- columns (used for alignment), then scale to the new level width.
    local new_col = math.floor(col / old_sw) * new_sw + col % old_sw

    -- Step 3: emit that many columns as spaces, or as tabs + spaces.
    local indent
    if vim.bo[buf].expandtab then
      indent = string.rep(" ", new_col)
    else
      indent = string.rep("\t", math.floor(new_col / new_ts)) .. string.rep(" ", new_col % new_ts)
    end

    -- Only write lines that changed. One 'u' undoes the whole command.
    if indent ~= ws then
      vim.api.nvim_buf_set_lines(buf, i - 1, i, false, { indent .. rest })
    end
  end
end

-- :IndentLLVM   -> change settings only
-- :IndentLLVM!  -> change settings AND rewrite existing indentation
for name, style in pairs({ IndentLLVM = "llvm", IndentTabs = "tabs" }) do
  vim.api.nvim_create_user_command(name, function(cmd)
    local buf = vim.api.nvim_get_current_buf()
    if cmd.bang then
      convert(buf, style)
    else
      apply(buf, style)
    end
  end, { bang = true, desc = "Set indentation style: " .. style })
end

-- Optional: use LLVM style automatically for anything inside an
-- llvm-project checkout. BufWinEnter runs after filetype plugins and
-- .editorconfig, so these settings aren't overwritten by them.
vim.api.nvim_create_autocmd("BufWinEnter", {
  pattern = "*/llvm-project/*",
  callback = function(ev)
    -- Makefiles require real tabs. The flag stops us from undoing a
    -- manual :IndentTabs when you revisit the buffer.
    if vim.bo[ev.buf].filetype ~= "make" and not vim.b[ev.buf].indent_set then
      apply(ev.buf, "llvm")
      vim.b[ev.buf].indent_set = true
    end
  end,
})

return M
