local config = require("uber_queryrunner.config")
local runner = require("uber_queryrunner.runner")

local M = {}

function M.setup(opts)
  config.setup(opts)

  local cfg = config.get()
  vim.keymap.set("v", cfg.keymaps.run_query, function()
    -- Exit visual mode first so '< and '> marks are set to the selection.
    vim.cmd("normal! \27")
    runner.run_query()
  end, { desc = "Run selected query via queryrunner and save to CSV" })
end

return M
