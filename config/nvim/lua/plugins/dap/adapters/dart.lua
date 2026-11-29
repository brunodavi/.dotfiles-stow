-- Adapter embutido no SDK do Dart (`dart debug_adapter`), chamado pelo fvm.
-- Não instala nada: o SDK que o fvm já baixou tem o adapter dentro.
-- Exige um projeto com `.fvmrc` (fvm use <versão>).
return {
  type = "executable",
  command = "fvm",
  args = { "dart", "debug_adapter" },
}
