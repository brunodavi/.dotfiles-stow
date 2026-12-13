local dap = require("dap")
dap.defaults.python.exception_breakpoints = { "raised" }

local python_path = require("plugins.dap.utils").python_path

local function arguments()
  local input = vim.fn.input("Arguments: ")

  if input == "" then
    return {}
  end

  return vim.split(input, " ", { trimempty = true })
end

local function base_config(name)
  return {
    type = "python",
    request = "launch",
    name = name,
    cwd = "${workspaceFolder}",
    pythonPath = python_path,
    justMyCode = true,
  }
end

local launch = base_config("Launch file")
launch.program = "${file}"

local launch_args = base_config("Launch file with arguments")
launch_args.program = "${file}"
launch_args.args = arguments

local launch_module = base_config("Launch module")
launch_module.module = function()
  return vim.fn.expand("<cword>")
end

local launch_with_terminal = base_config("Launch file (Terminal Integrated)")
launch_with_terminal.program = "${file}"
launch_with_terminal.console = 'integratedTerminal'

local launch_args_with_terminal = base_config("Launch file with arguments (Terminal Integrated)")
launch_args_with_terminal.program = "${file}"
launch_args_with_terminal.args = arguments
launch_args_with_terminal.console = 'integratedTerminal'

return {
  launch,
  launch_args,
  launch_module,

  launch_with_terminal,
  launch_args_with_terminal,
  {
    type = "python",
    request = "attach",
    name = "Attach to 127.0.0.1:5678",
    host = "127.0.0.1",
    port = 5678,
  },
}
