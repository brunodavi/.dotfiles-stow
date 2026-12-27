-- Instalação manual (sem Mason): o servidor jdtls vem do PATH.
--   Termux: pkg install jdtls (se disponível) ou baixe o Eclipse JDT LS
--   PC:     instale o jdtls pelo gerenciador da distro
-- Autocomplete Android sem Gradle: o projeto declara fontes e o
-- android.jar em .project/.classpath; aqui entram as libs de referência
-- como fallback, incluindo o android.jar do pacote ecj do Termux.

local libraries = { "android.jar" }
local candidates = {
  vim.fn.expand("~/Android/Sdk/platforms/android-34/android.jar"),
  vim.fn.expand("~/android-sdk/platforms/android-34/android.jar"),
  (vim.env.ANDROID_HOME or "") .. "/platforms/android-34/android.jar",
  (vim.env.PREFIX or "") .. "/share/java/android.jar", -- fallback Termux
}
for _, path in ipairs(candidates) do
  if path ~= "" and vim.fn.filereadable(path) == 1 then
    table.insert(libraries, path)
    break
  end
end

return {
  -- cmd fica o padrão do lspconfig, que passa o -data do workspace
  root_markers = {
    ".classpath",
    ".project",
    "build.gradle",
    "settings.gradle",
    "pom.xml",
    ".git",
  },
  settings = {
    java = {
      project = {
        referencedLibraries = libraries,
      },
      format = {
        settings = {
          tabSize = 4,
          insertSpaces = true,
        },
      },
      completion = {
        importOrder = { "java", "javax", "android", "androidx", "" },
      },
    },
  },
}
