local function find_debugpy_python()
  local candidates = {
    vim.env.DEBUGPY_PYTHON,
    vim.fn.expand("~/.venvs/debugpy/bin/python"),
    vim.fn.expand("~/.virtualenvs/debugpy/bin/python"),
  }

  for _, python in ipairs(candidates) do
    if python and python ~= "" and vim.fn.executable(python) == 1 then
      return python
    end
  end

  if vim.fn.executable("python3") == 1 then
    vim.fn.system({ "python3", "-c", "import debugpy" })

    if vim.v.shell_error == 0 then
      return "python3"
    end
  end
end

return function(callback)
  local tool_bin = (vim.env.UV_TOOL_BIN_DIR or vim.fn.expand("~/.local/bin"))
    .. "/debugpy-adapter"

  if vim.fn.executable("debugpy-adapter") == 1 then
    callback({
      type = "executable",
      command = "debugpy-adapter",
      args = {},
    })
    return
  end

  if vim.fn.executable(tool_bin) == 1 then
    callback({
      type = "executable",
      command = tool_bin,
      args = {},
    })
    return
  end

  local python = find_debugpy_python()

  if python then
    callback({
      type = "executable",
      command = python,
      args = { "-m", "debugpy.adapter" },
    })
    return
  end

  vim.notify_once(
    "DAP: debugpy não encontrado. Instale com: uv tool install debugpy",
    vim.log.levels.ERROR,
    { title = "DAP" }
  )

  callback(nil)
end
