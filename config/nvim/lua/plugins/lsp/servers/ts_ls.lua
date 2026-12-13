local npm_root = vim.fn.trim(vim.fn.system("npm root -g"))

return {
  init_options = {
    tsserver = {
      fallbackPath = npm_root .. "/typescript/lib",
    },
  },
}
