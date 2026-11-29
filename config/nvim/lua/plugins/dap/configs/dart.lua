-- Configurações para o filetype `dart` (serve para Dart puro e para Flutter).
-- `type` aponta para o adapter: "dart" = dart debug_adapter, "flutter" = flutter debug_adapter.
-- Para Dart a lista de args é `args`; para Flutter são `toolArgs`.
require("dap").defaults.dart.exception_breakpoints = { "All" }
require("dap").defaults.flutter.exception_breakpoints = { "All" }

return {
  {
    type = "dart",
    request = "launch",
    name = "Launch dart file",
    program = "${file}",
    cwd = "${workspaceFolder}",
  },
  {
    type = "dart",
    request = "launch",
    name = "Launch dart (bin/)",
    program = "${workspaceFolder}/bin/main.dart",
    cwd = "${workspaceFolder}",
  },
  {
    type = "flutter",
    request = "launch",
    name = "Launch flutter app",
    program = "${workspaceFolder}/lib/main.dart",
    cwd = "${workspaceFolder}",
    toolArgs = {},
  },
}
