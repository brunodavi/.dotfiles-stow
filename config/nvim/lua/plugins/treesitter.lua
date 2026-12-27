return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")

    ts.setup({
      install_dir = vim.fn.stdpath("data") .. "/site",
    })

    if vim.fn.executable("tree-sitter") == 1 then
        ts.install({
            "nim",
            "c",
            "cpp",
            "c_sharp",
            "dart",
            "go",
            "python",
            "javascript",
            "typescript",
            "tsx",
            "lua",
            "vim",
            "vimdoc",
            "query",
            "json",
            "yaml",
            "toml",
            "bash",
            "java",
            "html",
            "css",
            "xml",
            "markdown",
            "markdown_inline",
            "regex",
            "diff",
            "gitcommit",
            "gitignore",
            "dockerfile",
            "sql",
        })
    end

    vim.api.nvim_create_autocmd("FileType", {
      callback = function()
        pcall(vim.treesitter.start)
      end,
    })
  end,
}
