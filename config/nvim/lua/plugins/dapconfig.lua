local configs_dir = vim.fn.stdpath("config") .. "/lua/plugins/dap/configs"

local function files_in(dir)
  if vim.fn.isdirectory(dir) ~= 1 then
    return {}
  end

  return vim.fn.readdir(dir, function(name)
    return vim.endswith(name, ".lua")
  end)
end

local filetypes = {}

for _, file in ipairs(files_in(configs_dir)) do
  filetypes[#filetypes + 1] = file:sub(1, -5)
end

return {
  "mfussenegger/nvim-dap",
  ft = #filetypes > 0 and filetypes or nil,

  config = function()
    local dap = require("dap")
    local base = "plugins.dap."

    -- Adapters
    local adapters_dir = vim.fn.stdpath("config")
      .. "/lua/plugins/dap/adapters"

    for _, file in ipairs(files_in(adapters_dir)) do
      local name = file:sub(1, -5)
      dap.adapters[name] = require(base .. "adapters." .. name)
    end

    -- Configurações
    for _, file in ipairs(files_in(configs_dir)) do
      local name = file:sub(1, -5)
      dap.configurations[name] = require(base .. "configs." .. name)
    end

    require(base .. "utils").setup()
  end,
}
