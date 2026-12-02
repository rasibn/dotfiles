-- Sourced by `nvim -S`; reads the spec written by review-open.
-- Line 1: mode ("diff" | "files"); remaining lines: DiffviewOpen args or entries.
local path = vim.env.REVIEW_OPEN_SPEC
if not path or vim.fn.filereadable(path) == 0 then
  vim.notify("review-open: spec file missing", vim.log.levels.ERROR)
  return
end
local lines = vim.fn.readfile(path)
os.remove(path)
local mode = table.remove(lines, 1)

local function parse(entry)
  -- path[:line[:col]][:note]
  local file, lnum, col, note = entry:match("^(.-):(%d+):(%d+):?%s*(.*)$")
  if not file then
    file, lnum, note = entry:match("^(.-):(%d+):?%s*(.*)$")
  end
  if not file then
    file = entry
  end
  return {
    filename = vim.fn.fnamemodify(file, ":p"),
    lnum = tonumber(lnum) or 1,
    col = tonumber(col) or 1,
    text = (note and note ~= "") and note or vim.fn.fnamemodify(file, ":."),
  }
end

vim.schedule(function()
  if mode == "diff" then
    local ok, err = pcall(vim.cmd, { cmd = "DiffviewOpen", args = lines })
    if not ok then
      vim.notify("review-open: " .. tostring(err), vim.log.levels.ERROR)
    end
    return
  end

  local items = {}
  for _, entry in ipairs(lines) do
    if entry ~= "" then
      table.insert(items, parse(entry))
    end
  end
  vim.fn.setqflist({}, " ", { title = "Review", items = items })
  vim.cmd("silent! only")
  vim.cmd("cfirst")
  vim.cmd("botright copen")
  vim.cmd("wincmd p")
end)
