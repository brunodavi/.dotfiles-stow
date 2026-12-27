return {
  {
    dir = vim.fn.stdpath("config"),
    lazy = false,
    priority = 1000,
    config = function()
      require("config.options")
      require("config.keymaps")
      require("config.indents")
      require("config.advanced.disable_italic")
      require("config.advanced.terminal")
    end,
  },
}
