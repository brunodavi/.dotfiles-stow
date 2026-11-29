-- Debug adapter do Python (debugpy). Nada é instalado automaticamente,
-- escolha UM dos métodos e deixe o comando disponível:
--
--   uv tool install debugpy                    -> cria o comando `debugpy-adapter` no PATH
--   python3 -m venv ~/.venvs/debugpy           -> ~/.venvs/debugpy/bin/python
--   ~/.venvs/debugpy/bin/pip install debugpy
--
-- Retornamos uma factory (função) em vez de uma tabela: o debugpy só é
-- procurado — e o aviso só aparece — na hora de realmente depurar Python.

local function python_with_debugpy()
  local candidates = {}

  local function add(python)
    if python and python ~= "" then
      candidates[#candidates + 1] = python
    end
  end

  add(vim.env.DEBUGPY_PYTHON) -- override: export DEBUGPY_PYTHON=/caminho/para/python
  add(vim.fn.expand "~/.venvs/debugpy/bin/python")
  add(vim.fn.expand "~/.virtualenvs/debugpy/bin/python")

  for _, python in ipairs(candidates) do
    if vim.fn.executable(python) == 1 then
      return python
    end
  end

  -- último caso: um python3 do sistema que já tenha o debugpy
  vim.fn.system { "python3", "-c", "import debugpy" }
  if vim.v.shell_error == 0 then
    return "python3"
  end
end

return function(callback)
  -- 1. binário instalado pelo `uv tool install debugpy` (ou pipx)
  local tool_bin = (vim.env.UV_TOOL_BIN_DIR or vim.fn.expand "~/.local/bin") .. "/debugpy-adapter"
  if vim.fn.executable "debugpy-adapter" == 1 then
    callback { type = "executable", command = "debugpy-adapter", args = {} }
    return
  elseif vim.fn.executable(tool_bin) == 1 then
    callback { type = "executable", command = tool_bin, args = {} }
    return
  end

  -- 2. python que tenha o debugpy
  local python = python_with_debugpy()
  if python then
    callback { type = "executable", command = python, args = { "-m", "debugpy.adapter" } }
    return
  end

  vim.notify_once(
    "DAP: debugpy não encontrado. Instale com: uv tool install debugpy",
    vim.log.levels.WARN,
    { title = "DAP" }
  )
  callback { type = "executable", command = "python3", args = { "-m", "debugpy.adapter" } }
end
