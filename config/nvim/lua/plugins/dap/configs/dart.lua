local dap = require("dap")

dap.defaults.dart.exception_breakpoints = { "All" }
dap.defaults.flutter.exception_breakpoints = { "All" }

local dart = {
  type = "dart",
  request = "launch",
  name = "Launch dart file",
  program = "${file}",
  cwd = "${workspaceFolder}",
  debugSdkLibraries = false,
  debugExternalPackageLibraries = false,
}

local dart_bin = {
  type = "dart",
  request = "launch",
  name = "Launch dart (bin/)",
  program = "${workspaceFolder}/bin/main.dart",
  cwd = "${workspaceFolder}",
  debugSdkLibraries = false,
  debugExternalPackageLibraries = false,
}

local flutter = {
  type = "flutter",
  request = "launch",
  name = "Launch flutter app",
  program = "${workspaceFolder}/lib/main.dart",
  cwd = "${workspaceFolder}",
  toolArgs = {},
  debugSdkLibraries = false,
  debugExternalPackageLibraries = false,
}

return {
  dart,
  dart_bin,
  flutter,
}
