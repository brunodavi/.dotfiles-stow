-- Instalação manual, versões mais novas compatíveis:
--   npm i -g typescript-language-server@6.1.0 typescript@5.9.3
-- O servidor vem do PATH. O fallbackPath só entra se o TypeScript
-- global tiver tsserver.js (o TS 7 não tem e quebraria o LSP).

local npm_root = vim.fn.trim(vim.fn.system({ "npm", "root", "-g" }))
local ts_lib = npm_root .. "/typescript/lib"

if vim.fn.filereadable(ts_lib .. "/tsserver.js") ~= 1 then
  return {}
end

return {
  init_options = {
    tsserver = {
      fallbackPath = ts_lib,
    },
  },
}
