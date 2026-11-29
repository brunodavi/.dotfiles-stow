local M = {}

--- Decide se um frame do debugger pertence ao "meu código" (projeto próprio).
---
--- Um frame conta como código meu quando a fonte:
---   * é um arquivo local real (caminho existe e está abaixo da cwd), OU
---   * não tem URL de origem (padrão em linguagens sem path absoluto, como Python).
---
--- O que NÃO é "meu código": pacotes externos, `node_modules`, `.venv`, SDKs,
--- bibliotecas do sistema, etc. — tudo isso a gente ignora no filtro, exceto
--- quando o filtro está DESATIVADO (justMyCode = false).
---@param frame any fonte de stack (`dap.StackFrame` ou config genérica)
---@param cwd string diretório atual do projeto
---@return boolean
local function is_own_code(frame, cwd)
  if not frame or not frame.source then
    -- sem fonte: considera código próprio só se não tiver URL (ex.: Python)
    return type(frame) == "table" and not frame.url then true else false end
  end

  local src = frame.source
  if type(src) == "table" and src.name and src.path then
    -- caminho real: o arquivo existe e está dentro do projeto?
    if vim.fn.filereadable(src.path) == 1 then
      if vim.startswith(vim.fn.fnamemodify(src.path, ":h"), vim.fn.fnamemodify(cwd, ":h")) then
        return true
      end
    end
    -- source.path ausente (alguns adaptadores só dão name) -> confiança no name,
    -- mas desconfia de nomes que são tipicamente pacotes/padding do sistema.
    if not src.path and src.name then
      return not M.is_external_module_name(src.name)
    end
  end

  -- URL de origem: só código próprio se a URL estiver no projeto (ex.: dart/flutter)
  if type(src) == "table" and src.url then
    local u = vim.split(src.url, "#")
    local path = u[1]:match("(.*[^/])$")
    return path and vim.fn.filereadable(vim.expand(path)) == 1
      and not (src.url:match("node_modules") or src.url:match("%(stack %)"))
  end

  -- caso ambíguo: considera próprio para não travar
  return true
end

-- Nomes de módulo que o adaptador só passa como `name` (Python em especial).
-- Devem ser excluídos: são tipicamente pacotes externos / venv do sistema,
-- nunca código fonte que você escreve no projeto.
---@param name string nome do arquivo/módulo sem extensão
---@return boolean true = é módulo externo -> ignorar (não é meu código)
local function is_external_module_name(name)
  if type(name) ~= "string" or name == "" then return false end
  local lower = name:lower()
  -- venv do sistema/interpretador + sites de instalação de pacotes
  if lower:match("(%b())") then return true end
  for _, p in ipairs({
      "site-packages", "dist-packages", "node_modules", "\.venv", ".tox",
      "__pycache__", "%[Core%]", "%[builtin%]",
    }) do
    if lower:find(p, 1, true) then return true end
  end
  -- módulo top-level genérico (sem sub-pasta): ex.: "os", "json" ->builtin.
  -- Pula módulos como "meu_projeto/modulo.py" ou "package/modulo.dart",
  -- que contêm uma pasta de primeiro nível e são provavelmente do projeto.
  return not name:match("/") and #name.split(".") == 1
    and lower ~= "init"
    and vim.tbl_contains({
        "__future__", "asyncio", "ctypes", "enum", "functools",
        "importlib", "itertools", "logging", "os", "re", "sys",
        "tempfile", "typing", "warnings", "pathlib", "collections",
      }, name)
end

--- Ativa/desativa o filtro "só meu código" para step-over/step-into.
---
--- Como funciona por adaptador:
---   * Python (debugpy) e Dart/Flutter: chamamos `setNextStepFilterFunction`,
---     que decide, frame a frame, se o debugger entra ou pula. Quando o filtro
---     está ligado, só "entra" em frames que são do meu código.
---   * Adaptadores antigos sem suporte: usamos o fallback embutido do nvim-dap,
---     trocando `step_into` por uma versão que filtra antes de chamar o adaptador.
---@param enable boolean
local function set_step_filter(enable)
  local dap = require("dap")
  if not enable then
    -- desligar: volta a entrar em qualquer frame (inclusive de terceiros)
    dap.setNextStepFilterFunction(nil)
    vim.notify("DAP: step -> entrar em QUALQUER pacote (incl. dependências)",
      vim.log.levels.INFO, { title = "DAP" })
    return
  end

  -- ligar: passo só nos frames do meu código pelo debugger.
  dap.setNextStepFilterFunction(function(frame)
    return is_own_code(frame)
  end)
  vim.notify("DAP: step -> SÓ dentro do meu código (ignora dependências)",
    vim.log.levels.INFO, { title = "DAP" })
end

M.python_path = function()
  local env = vim.env.VIRTUAL_ENV
  if env and env ~= "" then
    return env .. "/bin/python"
  end

  local cwd = vim.fn.getcwd()
  for _, dir in ipairs({ "/.venv/bin/python", "/venv/bin/python" }) do
    local python = cwd .. dir
    if vim.fn.executable(python) == 1 then
      return python
    end
  end

  return "python3"
end

-- janelas float do DAP que estão abertas agora
local function dap_floats()
  local wins = {}
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "dap-float" then
      wins[win] = true
    end
  end
  return wins
end

-- Abre um float do DAP com foco nele. <Esc> ou `q` fecha e volta pro código.
-- Se der erro no meio, fecha o float que ficou órfão e só avisa (não trava).
local function open_float(open)
  local prev = vim.api.nvim_get_current_win()
  local before = dap_floats()

  local ok, view = pcall(open)
  if not ok then
    for win in pairs(dap_floats()) do
      if not before[win] then
        pcall(vim.api.nvim_win_close, win, true)
      end
    end
    vim.notify(view, vim.log.levels.WARN, { title = "DAP" })
    return
  end

  local function close()
    if vim.api.nvim_win_is_valid(prev) then
      vim.api.nvim_set_current_win(prev)
    end
    if view.win and vim.api.nvim_win_is_valid(view.win) then
      view.close()
    end
  end

  if view.buf and vim.api.nvim_buf_is_valid(view.buf) then
    vim.keymap.set("n", "<Esc>", close, { buffer = view.buf, nowait = true, silent = true, desc = "close" })
    vim.keymap.set("n", "q", close, { buffer = view.buf, nowait = true, silent = true, desc = "close" })
  end
end

-- janela do REPL do DAP visível agora?
local function repl_visible()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "dap-repl" then
      return true
    end
  end
  return false
end

local function require_session()
  if not require("dap").session() then
    vim.notify("DAP: nenhuma sessão de debug ativa", vim.log.levels.INFO, { title = "DAP" })
    return false
  end
  return true
end

M.setup = function()
  vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError", linehl = "", numhl = "" })
  vim.fn.sign_define("DapBreakpointCondition", { text = "◐", texthl = "DiagnosticError", linehl = "", numhl = "" })
  vim.fn.sign_define("DapLogPoint", { text = "◆", texthl = "DiagnosticInfo", linehl = "", numhl = "" })
  vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticWarn", linehl = "CursorLine", numhl = "" })

  local map = vim.keymap.set

  -- Exception breakpoints: "para em QUALQUER exceção" (raised / All) está
  -- setado por type, não global — veja os configs por filetype:
  --   python -> { "raised" }   (debugpy: raised | uncaught | userUnhandled)
  --   dart/flutter -> { "All" }   (Dart: All | Unhandled)
  -- Pra trocar pra uma sessão só, use <leader>dE.

  -- Log points e output do debug vão pro REPL (que fica escondido por padrão):
  -- abre a janela do REPL sozinho quando a sessão começa, se ainda não estiver visível.
  require("dap").listeners.after.event_initialized["plugins.dap"] = function()
    if not repl_visible() then
      require("dap.repl").open({ height = 12 })
    end
  end

  local function with_desc(desc)
    return { silent = true, desc = desc }
  end

  -- 'só meu código' no step: passo o debugger só nos frames do meu projeto,
  -- ignorando node_modules/.venv/site-packages/SDK de terceiros.
  local filter_on = false
  map("n", "<leader>dF",
    function()
      set_step_filter(filter_on = not filter_on)
    end,
    with_desc "toggle my-code step filter")

  -- controle da sessão
  map("n", "<leader>dc", function()
    require("dap").continue()
  end, with_desc "start/continue")
  map("n", "<leader>do", function()
    require("dap").step_over()
  end, with_desc "step over")
  map("n", "<leader>di", function()
    require("dap").step_into()
  end, with_desc "step into")
  map("n", "<leader>du", function()
    require("dap").step_out()
  end, with_desc "step out")
  map("n", "<leader>dt", function()
    require("dap").terminate()
  end, with_desc "terminate")

  -- breakpoints
  -- breakpoint na linha do cursor (pra não apagar condition/hit/log já setados)
  local function cursor_bp()
    local bufnr = vim.api.nvim_get_current_buf()
    local lnum = vim.fn.line "."
    for _, bps in pairs(require("dap.breakpoints").get(bufnr)) do
      for _, bp in ipairs(bps) do
        if bp.buf == bufnr and bp.line == lnum then
          return bp
        end
      end
    end
  end

  map("n", "<leader>db", function()
    require("dap").toggle_breakpoint()
  end, with_desc "toggle breakpoint")

  map("n", "<leader>dB", function()
    local bp = cursor_bp()
    local condition = vim.fn.input "Breakpoint condition: "
    if condition == "" then
      return
    end
    require("dap").set_breakpoint(condition, bp and bp.hitCondition, bp and bp.logMessage)
  end, with_desc "conditional breakpoint")

  -- contador: para só quando a expressão de contagem for verdadeira
  map("n", "<leader>dH", function()
    local bp = cursor_bp()
    local hit = vim.fn.input "Hit condition (10 | >=10 | %5): "
    if hit == "" then
      return
    end
    require("dap").set_breakpoint(bp and bp.condition, hit, bp and bp.logMessage)
  end, with_desc "hit count breakpoint")

  map("n", "<leader>dl", function()
    local bp = cursor_bp()
    local msg = vim.fn.input "Log message: "
    if msg == "" then
      return
    end
    require("dap").set_breakpoint(bp and bp.condition, bp and bp.hitCondition, msg)
  end, with_desc "log point")

  -- inspeção
  map("n", "<leader>dr", function()
    require("dap.repl").toggle()
  end, with_desc "toggle repl")

  -- exceções: escolhe onde o debugger para quando dá erro.
  -- As opções vêm das capabilities do adaptador ativo:
  --   debugpy        -> raised | uncaught | userUnhandled
  --   dart/flutter  -> All | Unhandled
  -- "Todos" = para em qualquer exceção; "Nenhum" = não para;
  -- "Padrão do adaptador" = o que o adaptador recomenda.
  map("n", "<leader>dE", function()
    if not require_session() then
      return
    end
    local session = require("dap").session()
    local filters = session.capabilities and session.capabilities.exceptionBreakpointFilters
    if not filters or #filters == 0 then
      vim.notify("DAP: este adaptador não expõe filtros de exceção", vim.log.levels.INFO, { title = "DAP" })
      return
    end

    local items = {}
    for _, f in ipairs(filters) do
      items[#items + 1] = {
        label = f.label or f.filter,
        desc = f.description,
        filters = { f.filter },
      }
    end

    local all = {}
    local all_labels = {}
    for _, f in ipairs(filters) do
      all[#all + 1] = f.filter
      all_labels[#all_labels + 1] = f.label or f.filter
    end
    items[#items + 1] = { label = "Todos", desc = table.concat(all_labels, ", "), filters = all }
    items[#items + 1] = { label = "Nenhum", desc = "não parar em exceção", filters = {} }
    items[#items + 1] = { label = "Padrão do adaptador", desc = "o que o adaptador recomenda", filters = "default" }

    vim.ui.select(items, {
      prompt = "Parar em exceção:",
      format_item = function(item)
        return item.desc and (item.label .. " — " .. item.desc) or item.label
      end,
    }, function(choice)
      if not choice then
        return
      end
      require("dap").set_exception_breakpoints(choice.filters)
      vim.notify("DAP: exceção -> " .. choice.label, vim.log.levels.INFO, { title = "DAP" })
    end)
  end, with_desc "exception breakpoints")

  map("n", "<leader>dv", function()
    if not require_session() then
      return
    end
    open_float(function()
      return require("dap.ui.widgets").hover()
    end)
  end, with_desc "value under cursor")

  map("n", "<leader>ds", function()
    if not require_session() then
      return
    end
    open_float(function()
      local widgets = require "dap.ui.widgets"
      return widgets.centered_float(widgets.scopes)
    end)
  end, with_desc "scopes")
end

return M
