local config = require("uber_queryrunner.config")
local venv = require("uber_queryrunner.venv")

local M = {}

local plugin_root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h:h")
local script_path = plugin_root .. "/python/run_query.py"

--- Returns the visually selected text as a single string, joined by newlines.
local function get_visual_selection()
  local start_pos = vim.fn.getpos("'<")
  local end_pos = vim.fn.getpos("'>")
  local start_row, start_col = start_pos[2] - 1, start_pos[3] - 1
  local end_row, end_col = end_pos[2] - 1, end_pos[3]

  local lines = vim.api.nvim_buf_get_text(0, start_row, start_col, end_row, end_col, {})
  return table.concat(lines, "\n")
end

--- Finds unique `{...}` placeholders in `text`, in order of first appearance.
local function find_placeholders(text)
  local seen = {}
  local ordered = {}
  for placeholder in text:gmatch("%b{}") do
    if not seen[placeholder] then
      seen[placeholder] = true
      table.insert(ordered, placeholder)
    end
  end
  return ordered
end

--- Prompts the user to fill in each placeholder, one at a time, and returns
--- the formatted query text. Calls `callback(formatted_text)` when done.
local function format_query(query, callback)
  local placeholders = find_placeholders(query)

  local function step(i)
    if i > #placeholders then
      callback(query)
      return
    end
    local placeholder = placeholders[i]
    vim.ui.input({ prompt = "Fill in " .. placeholder .. ": " }, function(value)
      if value == nil then
        return -- user cancelled
      end
      query = query:gsub(vim.pesc(placeholder), (value:gsub("%%", "%%%%")))
      step(i + 1)
    end)
  end

  step(1)
end

local function run(cfg, filename, query)
  local ok, err = venv.ensure(cfg.venv_dir)
  if not ok then
    vim.notify("uber_queryrunner: " .. err, vim.log.levels.ERROR)
    return
  end

  local query_file = vim.fn.tempname()
  local f = io.open(query_file, "w")
  f:write(query)
  f:close()

  local output_path = "/tmp/" .. filename .. ".csv"
  local python = venv.python_path(cfg.venv_dir)

  local stderr_lines = {}
  vim.fn.jobstart({
    python,
    script_path,
    "--query-file",
    query_file,
    "--output",
    output_path,
    "--user-email",
    cfg.user_email,
    "--datasource",
    cfg.datasource,
    "--timeout",
    tostring(cfg.timeout),
  }, {
    stderr_buffered = true,
    on_stderr = function(_, data)
      for _, line in ipairs(data) do
        if line ~= "" then
          table.insert(stderr_lines, line)
        end
      end
    end,
    on_exit = function(_, code)
      os.remove(query_file)
      if code == 0 then
        vim.notify("uber_queryrunner: saved results to " .. output_path, vim.log.levels.INFO)
      else
        vim.notify("uber_queryrunner: query failed: " .. table.concat(stderr_lines, "\n"), vim.log.levels.ERROR)
      end
    end,
  })
end

--- Entry point, meant to be invoked from a visual-mode keymap.
function M.run_query()
  local cfg = config.get()
  if not cfg.user_email then
    vim.notify("uber_queryrunner: user_email is not configured", vim.log.levels.ERROR)
    return
  end

  local query = get_visual_selection()
  if query == "" then
    vim.notify("uber_queryrunner: no query selected", vim.log.levels.WARN)
    return
  end

  vim.ui.input({ prompt = "CSV filename: " }, function(filename)
    if filename == nil or filename == "" then
      return
    end
    filename = filename:gsub("%.csv$", "")

    format_query(query, function(formatted)
      run(cfg, filename, formatted)
    end)
  end)
end

return M
