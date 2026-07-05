local M = {}

local defaults = {
  user_email = nil, -- required; email to authenticate with queryrunner
  venv_dir = vim.fn.expand("~/.uber_queryrunner_venv"),
  timeout = 1800,
  datasource = "presto",
  keymaps = {
    run_query = "<leader>qr",
  },
}

local state = vim.deepcopy(defaults)

function M.setup(opts)
  state = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})
end

function M.get()
  return state
end

function M.reset()
  state = vim.deepcopy(defaults)
end

return M
