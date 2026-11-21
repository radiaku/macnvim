return {
  "utilyre/sentiment.nvim",
  version = "*",
  event = "VeryLazy", -- keep for lazy loading
  opts = {
    -- config
  },
  init = function()
    -- `matchparen.vim` needs to be disabled manually in case of lazy loading
    vim.g.loaded_matchparen = 1
  end,
  config = function(_, opts)
    require("sentiment").setup(opts)

    -- Upstream is archived, so patch it here. Portion.new builds its window from
    -- line("w0")/line("w$"), which can be stale when the deferred render runs
    -- before a redraw (after a jump, resize, etc.). The cursor row then falls
    -- outside the fetched lines and get_current_char indexes nil. Clamp the
    -- window so it always contains the cursor and stays within the buffer.
    local Portion = require("sentiment.ui.Portion")
    Portion.new = function(win, limit)
      local self = setmetatable({}, { __index = Portion })
      local buf = vim.api.nvim_win_get_buf(win)

      self.cursor = vim.api.nvim_win_get_cursor(win)
      self.cursor[2] = self.cursor[2] + 1
      local row = self.cursor[1]

      local top = math.min(vim.fn.line("w0", win), row)
      local bottom = math.max(vim.fn.line("w$", win), row)
      self.viewport = {
        math.max(top, row - limit, 1),
        math.min(bottom, row + limit, vim.api.nvim_buf_line_count(buf)),
      }

      self.lines = vim.api.nvim_buf_get_lines(buf, self.viewport[1] - 1, self.viewport[2], true)
      return self
    end
  end,
}
