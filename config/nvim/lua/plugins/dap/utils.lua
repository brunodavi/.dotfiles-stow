local M = {}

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

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = "DAP" })
end

local function is_dart_session(session)
  return session
    and session.config
    and (session.config.type == "dart" or session.config.type == "flutter")
end

local function is_python_session(session)
  return session
    and session.config
    and (session.config.type == "python" or session.config.type == "debugpy")
end

-- Atualiza as configurações de launch.
local function update_configs(enable)
  local dap = require("dap")

  for _, configs in pairs(dap.configurations) do
    if type(configs) == "table" then
      for _, config in ipairs(configs) do
        if type(config) == "table" then
          if config.type == "python" or config.type == "debugpy" then
            config.justMyCode = enable
          elseif config.type == "dart" or config.type == "flutter" then
            config.debugSdkLibraries = not enable
            config.debugExternalPackageLibraries = not enable
          end
        end
      end
    end
  end
end

local function set_step_filter(enable)
  local dap = require("dap")
  local session = dap.session()

  update_configs(enable)

  if is_dart_session(session) then
    session:request("updateDebugOptions", {
      debugSdkLibraries = not enable,
      debugExternalPackageLibraries = not enable,
    }, function(err)
      if err then
        notify("DAP: falha ao atualizar filtro Dart: " .. tostring(err),
          vim.log.levels.ERROR)
        return
      end

      notify(enable and "DAP: somente código próprio"
        or "DAP: incluindo SDK e pacotes externos")
    end)

    return
  end

  if is_python_session(session) then
    notify(
      "DAP Python: filtro alterado para próximas sessões. "
        .. "Reinicie a sessão para aplicar.",
      vim.log.levels.WARN
    )
    return
  end

  notify(enable and "DAP: Just My Code ativado para próximas sessões"
    or "DAP: depuração de bibliotecas externas ativada para próximas sessões")
end

local function dap_floats()
  local wins = {}

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "dap-float" then
      wins[win] = true
    end
  end

  return wins
end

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

    notify(view, vim.log.levels.WARN)
    return
  end

  if not view then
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
    vim.keymap.set("n", "<Esc>", close, {
      buffer = view.buf,
      nowait = true,
      silent = true,
      desc = "close",
    })

    vim.keymap.set("n", "q", close, {
      buffer = view.buf,
      nowait = true,
      silent = true,
      desc = "close",
    })
  end
end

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
    notify("DAP: nenhuma sessão de debug ativa")
    return false
  end

  return true
end

M.setup = function()
  local dap = require("dap")
  local map = vim.keymap.set

  vim.fn.sign_define("DapBreakpoint", {
    text = "●",
    texthl = "DiagnosticError",
    linehl = "",
    numhl = "",
  })

  vim.fn.sign_define("DapBreakpointCondition", {
    text = "◐",
    texthl = "DiagnosticError",
    linehl = "",
    numhl = "",
  })

  vim.fn.sign_define("DapLogPoint", {
    text = "◆",
    texthl = "DiagnosticInfo",
    linehl = "",
    numhl = "",
  })

  vim.fn.sign_define("DapStopped", {
    text = "▶",
    texthl = "DiagnosticWarn",
    linehl = "CursorLine",
    numhl = "",
  })

  local function with_desc(desc)
    return { silent = true, desc = desc }
  end

  -- Just My Code
  -- O padrão dos configs Python/Dart é ativado.
  -- O primeiro toggle desativa para permitir entrar em dependências.
  local mycode_step_on = true

  local function toggle_my_code_step()
    mycode_step_on = not mycode_step_on
    set_step_filter(mycode_step_on)
  end

  map("n", "<leader>dF", toggle_my_code_step,
    with_desc("toggle my-code step filter"))

  -- Controle da sessão
  map("n", "<leader>dc", dap.continue,
    with_desc("start/continue"))

  map("n", "<leader>do", dap.step_over,
    with_desc("step over"))

  map("n", "<leader>di", dap.step_into,
    with_desc("step into"))

  map("n", "<leader>du", dap.step_out,
    with_desc("step out"))

  map("n", "<leader>dt", dap.terminate,
    with_desc("terminate"))

  -- Breakpoints
  map("n", "<leader>db", dap.toggle_breakpoint,
    with_desc("toggle breakpoint"))

  local function cursor_bp()
    local bufnr = vim.api.nvim_get_current_buf()
    local lnum = vim.fn.line(".")

    for _, bps in pairs(require("dap.breakpoints").get(bufnr)) do
      for _, bp in ipairs(bps) do
        if bp.buf == bufnr and bp.line == lnum then
          return bp
        end
      end
    end
  end

  map("n", "<leader>dB", function()
    local bp = cursor_bp()
    local condition = vim.fn.input("Breakpoint condition: ")

    if condition == "" then
      return
    end

    dap.set_breakpoint(condition, bp and bp.hitCondition, bp and bp.logMessage)
  end, with_desc("conditional breakpoint"))

  map("n", "<leader>dH", function()
    local bp = cursor_bp()
    local hit = vim.fn.input("Hit condition (10 | >=10 | %5): ")

    if hit == "" then
      return
    end

    dap.set_breakpoint(bp and bp.condition, hit, bp and bp.logMessage)
  end, with_desc("hit count breakpoint"))

  map("n", "<leader>dl", function()
    local bp = cursor_bp()
    local msg = vim.fn.input("Log message: ")

    if msg == "" then
      return
    end

    dap.set_breakpoint(bp and bp.condition, bp and bp.hitCondition, msg)
  end, with_desc("log point"))

  -- REPL
  map("n", "<leader>dr", function()
    require("dap.repl").toggle()
  end, with_desc("toggle repl"))

  -- Exception breakpoints
  map("n", "<leader>dE", function()
    if not require_session() then
      return
    end

    local session = dap.session()
    local filters = session.capabilities
      and session.capabilities.exceptionBreakpointFilters

    if not filters or #filters == 0 then
      notify("DAP: este adaptador não expõe filtros de exceção")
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
    local labels = {}

    for _, f in ipairs(filters) do
      all[#all + 1] = f.filter
      labels[#labels + 1] = f.label or f.filter
    end

    items[#items + 1] = {
      label = "Todos",
      desc = table.concat(labels, ", "),
      filters = all,
    }

    items[#items + 1] = {
      label = "Nenhum",
      desc = "não parar em exceção",
      filters = {},
    }

    items[#items + 1] = {
      label = "Padrão do adaptador",
      desc = "o que o adaptador recomenda",
      filters = "default",
    }

    vim.ui.select(items, {
      prompt = "Parar em exceção:",
      format_item = function(item)
        return item.desc and (item.label .. " — " .. item.desc)
          or item.label
      end,
    }, function(choice)
      if not choice then
        return
      end

      dap.set_exception_breakpoints(choice.filters)
      notify("DAP: exceção -> " .. choice.label)
    end)
  end, with_desc("exception breakpoints"))

  -- Inspeção
  map("n", "<leader>dv", function()
    if not require_session() then
      return
    end

    open_float(function()
      return require("dap.ui.widgets").hover()
    end)
  end, with_desc("value under cursor"))

  map("n", "<leader>ds", function()
    if not require_session() then
      return
    end

    open_float(function()
      local widgets = require("dap.ui.widgets")
      return widgets.centered_float(widgets.scopes)
    end)
  end, with_desc("scopes"))
end

return M
