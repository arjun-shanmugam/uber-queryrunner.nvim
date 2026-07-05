# CLAUDE.md

## Overview

`uber-queryrunner.nvim` lets the user visually select a SQL query in Neovim,
fill in `{placeholder}` tokens, run it via `queryrunner_client`, and save the
results to `/tmp/<filename>.csv`. Modeled structurally on `todoist.nvim`
(no `plugin/` bootstrap dir, pure `lua/<name>/init.lua` module, `vim.fn.jobstart`
for async external processes, `vim.ui.input` for prompts).

## Decisions

- Visual-mode only keymap (`vim.keymap.set("v", ...)`), since the feature only
  makes sense on a selected query.
- Query execution lives in a standalone `python/run_query.py` script (not
  inlined shell commands), so it's independently testable and reusable.
- A dedicated virtualenv (`~/.uber_queryrunner_venv`) is created on first use
  and only ever has `queryrunner-client` installed directly into it, keeping
  it isolated from other Python environments on the box.
- CSV output uses `csv.QUOTE_ALL` to match the format of Queryrunner's own
  UI exports.

## Testing

No automated tests. Manual testing: visually select a query with no/some
`{}` placeholders, press `<leader>qr`, verify prompts and the resulting CSV
in `/tmp`.

## Pushing Code

I am currently working on SSH. When you want to push code, please use
arjun-shanmugam as the username and find my personal access token at
~/todoist.nvim/token. Always write detailed, clear, concise commit messages.
