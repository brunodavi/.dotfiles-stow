-- Filetypes que possuem config em lua/plugins/dap/configs/<filetype>.lua
-- (mesmo esquema do lspconfig: o nome do arquivo = a chave usada no dap)
local configs_dir = vim.fn.stdpath("config") .. "/lua/plugins/dap/configs"
local filetypes = {}

if vim.fn.isdirectory(configs_dir) == 1 then
  local files = vim.fn.readdir(configs_dir, function(name)
    return vim.endswith(name, ".lua")
  end)
  for _, file in ipairs(files) do
    filetypes[#filetypes + 1] = file:sub(1, -5)
  end
end

return {
  "mfussenegger/nvim-dap",
  -- lazy-load só nos filetypes que têm config pronta
  ft = #filetypes > 0 and filetypes or nil,
  config = function()
    local dap = require("dap")

    -- 1. Adapters: lua/plugins/dap/adapters/<nome>.lua -> dap.adapters.<nome>
    --    (define COMO o debug adapter é iniciado)
    local adapters_dir = vim.fn.stdpath("config") .. "/lua/plugins/dap/adapters"
    if vim.fn.isdirectory(adapters_dir) == 1 then
      local files = vim.fn.readdir(adapters_dir, function(name)
        return vim.endswith(name, ".lua")
      end)

      for _, file in ipairs(files) do
        local adapter_name = file:sub(1, -5)
        local adapter = require("plugins.dap.adapters." .. adapter_name)

        if type(adapter) == "function" or (type(adapter) == "table" and next(adapter) ~= nil) then
          dap.adapters[adapter_name] = adapter
        end
      end
    end

    -- 2. Configurations: lua/plugins/dap/configs/<filetype>.lua -> dap.configurations[<filetype>]
    --    (define O QUE rodar/depurar nesse filetype)
    if vim.fn.isdirectory(configs_dir) == 1 then
      local files = vim.fn.readdir(configs_dir, function(name)
        return vim.endswith(name, ".lua")
      end)

      for _, file in ipairs(files) do
        local ft = file:sub(1, -5)
        local configurations = require("plugins.dap.configs." .. ft)

        if type(configurations) == "table" and next(configurations) ~= nil then
          dap.configurations[ft] = configurations
        end
      end
    end

    -- 3. Keymaps e signs
    require("plugins.dap.utils").setup()
  end,
}
