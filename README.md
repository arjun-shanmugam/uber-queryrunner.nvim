# uber-queryrunner.nvim

Run a SQL query straight from a Neovim buffer against Uber's Presto/Hive via
[`queryrunner_client`](https://engdocs.uberinternal.com/queryrunner_client/usage.html)
and save the results as a CSV in `/tmp`.

## Requirements

- Neovim 0.9+
- `python3` available on `PATH` (used once to bootstrap a dedicated virtualenv)
- A `queryrunner_client`-compatible Uber email

## Installation (lazy.nvim)

```lua
{
  "arjun-shanmugam/uber-queryrunner.nvim",
  config = function()
    require("uber_queryrunner").setup({
      user_email = "your_ldap@uber.com",
    })
  end,
}
```

## Usage

1. Visually select a SQL query in any buffer.
2. Press `<leader>qr` (configurable, see below).
3. Enter a filename at the prompt — this becomes `/tmp/<filename>.csv`.
4. If the query contains `{placeholder}` tokens, you'll be prompted to fill in
   each one in turn.
5. The query runs asynchronously; a notification reports success (with the
   output path) or failure (with the error).

## Configuration

```lua
require("uber_queryrunner").setup({
  user_email = "your_ldap@uber.com",  -- required
  venv_dir = vim.fn.expand("~/.uber_queryrunner_venv"),
  datasource = "presto",
  timeout = 1800,
  keymaps = {
    run_query = "<leader>qr",
  },
})
```

## How it works

- The plugin is visual-mode only: the keymap is registered with
  `vim.keymap.set("v", ...)`.
- On first use, it creates a dedicated virtualenv at `venv_dir` containing only
  `queryrunner-client`, so it never pollutes your system/global Python
  environment. Subsequent runs reuse it.
- The actual query execution happens in `python/run_query.py`, a standalone,
  reusable script invoked via `vim.fn.jobstart` (async, non-blocking).

## License

MIT
