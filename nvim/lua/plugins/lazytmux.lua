return {
  {
    dir = vim.fn.expand "~/github.com/amjadjibon/lazytmux",
    name = "lazytmux",
    cmd = { "LazyTmux", "LazyTmuxToggle", "LazyTmuxClose" },
    keys = {
      { "<leader>lt", "<cmd>LazyTmux<cr>", desc = "Open LazyTmux" },
    },
    opts = {
      command = vim.fn.expand "~/.cargo/bin/lazytmux",
      width = 0.9,
      height = 0.9,
      border = "rounded",
    },
  },
}
