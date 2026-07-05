local M = {}

--- Returns the path to the venv's python3 executable.
function M.python_path(venv_dir)
  return venv_dir .. "/bin/python3"
end

--- Ensures the plugin's dedicated virtualenv exists and has queryrunner_client
--- installed. Creates it on first use. Returns true on success, false + error
--- message on failure.
function M.ensure(venv_dir)
  local python = M.python_path(venv_dir)
  if vim.fn.executable(python) == 1 then
    return true
  end

  vim.notify("uber_queryrunner: creating virtualenv at " .. venv_dir .. "...", vim.log.levels.INFO)

  local create_out = vim.fn.system({ "python3", "-m", "venv", venv_dir })
  if vim.v.shell_error ~= 0 then
    return false, "failed to create virtualenv: " .. create_out
  end

  local install_out = vim.fn.system({ python, "-m", "pip", "install", "--quiet", "queryrunner-client" })
  if vim.v.shell_error ~= 0 then
    return false, "failed to install queryrunner-client: " .. install_out
  end

  vim.notify("uber_queryrunner: virtualenv ready", vim.log.levels.INFO)
  return true
end

return M
