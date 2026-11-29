-- Configurações de debug para o filetype `python`.
-- Cada item precisa de: type (dap.adapters.<type>), request (launch|attach) e name.
require("dap").defaults.python.exception_breakpoints = { "raised" }

local python_path = require("plugins.dap.utils").python_path

return {
  {
    type = "python",
    request = "launch",
    name = "Launch file",
    program = "${file}",
    cwd = "${workspaceFolder}",
    console = "integratedTerminal",
    pythonPath = python_path,
  },
  {
    type = "python",
    request = "launch",
    name = "Launch file with arguments",
    program = "${file}",
    cwd = "${workspaceFolder}",
    console = "integratedTerminal",
    pythonPath = python_path,
    args = function()
      local input = vim.fn.input "Arguments: "
      if input == "" then
        return {}
      end
      return vim.split(input, " ")
    end,
  },
  {
    type = "python",
    request = "launch",
    name = "Launch module",
    module = function()
      return vim.fn.expand "<cword>"
    end,
    cwd = "${workspaceFolder}",
    console = "integratedTerminal",
    pythonPath = python_path,
  },
  {
    -- python -m debugpy --listen 127.0.0.1:5678 --wait-for-client meu_script.py
    type = "python",
    request = "attach",
    name = "Attach to 127.0.0.1:5678",
    host = "127.0.0.1",
    port = 5678,
  },
}
