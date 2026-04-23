local config = require("codediff.config")

local M = {}

local DEFAULT_FOLD_LEVEL = "0"

---@alias CodeDiffFoldSide "original"|"modified"

---@class CodeDiffDiffRange
---@field start_line integer
---@field end_line integer
---@field start_col? integer
---@field end_col? integer

---@class CodeDiffDiffChange
---@field original CodeDiffDiffRange
---@field modified CodeDiffDiffRange

---@class CodeDiffDiffResult
---@field changes CodeDiffDiffChange[]
---@field moves? table[]

---@param value integer
---@param min_value integer
---@param max_value integer
---@return integer
local function clamp(value, min_value, max_value)
  return math.max(min_value, math.min(value, max_value))
end

---@param range CodeDiffDiffRange|nil
---@param line_count integer
---@return integer|nil
---@return integer|nil
local function get_changed_span(range, line_count)
  if not range or line_count <= 0 then
    return nil, nil
  end

  local start_line = clamp(range.start_line or 1, 1, line_count)
  local end_line = math.max(start_line, (range.end_line or range.start_line or 1) - 1)
  end_line = clamp(end_line, 1, line_count)

  return start_line, end_line
end

---@param diff_result CodeDiffDiffResult|nil
---@param line_count integer
---@param side CodeDiffFoldSide
---@return table<integer, integer>
function M.build_fold_levels(diff_result, line_count, side)
  ---@type table<integer, integer>
  local levels = {}
  if line_count <= 0 or not diff_result or not diff_result.changes or #diff_result.changes == 0 then
    return levels
  end

  local context_lines = math.max(config.options.diff.fold_context or 2, 0)
  local min_fold_lines = math.max(config.options.diff.fold_min_lines or 4, 1)
  local next_fold_start = 1

  for _, change in ipairs(diff_result.changes) do
    local range = change[side]
    local changed_start, changed_end = get_changed_span(range, line_count)

    if changed_start and changed_end then
      local keep_start = math.max(1, changed_start - context_lines)
      local keep_end = math.min(line_count, changed_end + context_lines)

      if keep_start > next_fold_start and (keep_start - next_fold_start) >= min_fold_lines then
        for line = next_fold_start, keep_start - 1 do
          levels[line] = 1
        end
      end

      next_fold_start = math.max(next_fold_start, keep_end + 1)
    end
  end

  if next_fold_start <= line_count and (line_count - next_fold_start + 1) >= min_fold_lines then
    for line = next_fold_start, line_count do
      levels[line] = 1
    end
  end

  return levels
end

---@return string
function M.foldexpr()
  ---@type table<integer, integer>|nil
  local levels = vim.w.codediff_fold_levels
  if type(levels) ~= "table" then
    return DEFAULT_FOLD_LEVEL
  end

  local level = levels[vim.v.lnum]
  if not level then
    return DEFAULT_FOLD_LEVEL
  end

  return tostring(level)
end

---@param winid integer|nil
---@param diff_result CodeDiffDiffResult|nil
---@param side CodeDiffFoldSide
function M.apply_to_window(winid, diff_result, side)
  if not winid or not vim.api.nvim_win_is_valid(winid) then
    return
  end

  local bufnr = vim.api.nvim_win_get_buf(winid)
  if not bufnr or not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end

  vim.w[winid].codediff_fold_levels = M.build_fold_levels(diff_result, vim.api.nvim_buf_line_count(bufnr), side)

  vim.wo[winid].foldmethod = "expr"
  vim.wo[winid].foldexpr = "v:lua.require'codediff.ui.view.folds'.foldexpr()"
  vim.wo[winid].foldenable = true
  vim.wo[winid].foldlevel = 0
end

return M
