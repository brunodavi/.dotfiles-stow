-- Indentação por filetype, na convenção de cada linguagem dos LSPs
-- em lua/plugins/lsp/servers/ (sem padrão global)
local function indent(filetypes, width, expand)
  vim.api.nvim_create_autocmd("FileType", {
    pattern = filetypes,
    callback = function(args)
      if vim.b[args.buf].editorconfig then
        return
      end
      local opt = vim.bo[args.buf]
      opt.tabstop = width
      opt.shiftwidth = width
      opt.softtabstop = width
      opt.expandtab = expand
    end,
  })
end

indent({ "javascript", "typescript", "javascriptreact", "typescriptreact" }, 2, true) -- ts_ls
indent({ "html", "css", "scss", "less" }, 2, true) -- html, cssls
indent({ "dart", "nim", "lua", "json", "yaml" }, 2, true) -- dartls, nim_langserver
indent({ "python", "c", "cpp", "cs", "java" }, 4, true) -- jedi, clangd, omnisharp, jdtls
indent({ "go" }, 4, false) -- gopls: tab de verdade
