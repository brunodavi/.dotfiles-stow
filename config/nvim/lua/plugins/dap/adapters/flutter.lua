-- Adapter do Flutter (`flutter debug_adapter`), chamado pelo fvm.
-- Mesmo SDK/fvm do adapter dart, só muda o comando.
return {
  type = "executable",
  command = "fvm",
  args = { "flutter", "debug_adapter" },
}
