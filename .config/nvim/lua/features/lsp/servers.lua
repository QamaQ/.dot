-- Configuración de los servidores de LSP.
--
-- Los configs por servidor ANTES de enable: enable resuelve lsp.config[name]
-- en el arranque (doautoall) y, si aún no tienen `cmd`, los omite y el buffer
-- actual se queda sin cliente.

-- SchemaStore es opcional: si el plugin no está instalado (clone nuevo, fallo
-- de lazy...), un require sin proteger tumbaría este módulo y dejaría TODOS
-- los servidores sin registrar. Sin él se omiten los schemas y yamlls conserva
-- su schemaStore propio.
local has_schemastore, schemastore = pcall(require, "schemastore")

local json_settings = { validate = { enable = true } }
local yaml_settings = {}
if has_schemastore then
  json_settings.schemas = schemastore.json.schemas()
  -- Desactivar el schemaStore propio de yamlls para usar el de SchemaStore.
  yaml_settings.schemaStore = { enable = false, url = "" }
  yaml_settings.schemas = schemastore.yaml.schemas()
end

vim.lsp.config['lua_ls'] = {
  cmd = { 'lua-language-server' },
  filetypes = { 'lua' },
  root_markers = { { '.luarc.json', '.luarc.jsonc' }, '.git' },
  settings = {
    Lua = {
      -- No pise el runtime de Neovim con el de Lua 5.1 del sistema.
      workspace = { checkThirdParty = false },
      diagnostics = { globals = { 'vim' } },
    },
  },
}

vim.lsp.config("pyright", {
  cmd = { "pyright-langserver", "--stdio" },
  filetypes = { "python" },
  -- Sin esto pyright queda sin root y usa el cwd.
  root_markers = {
    "pyrightconfig.json",
    "pyproject.toml",
    "setup.py",
    "setup.cfg",
    "requirements.txt",
    ".git",
  },
})

vim.lsp.config("clangd", {
  cmd = { "clangd" },
  filetypes = { "c", "cpp", "objc", "objcpp" },
  root_markers = { "compile_commands.json", ".clangd", ".git" },
})

vim.lsp.config('qmlls', {
  cmd = { 'qmlls6' },
  filetypes = { 'qml' },
  -- El primer grupo que matchea gana (buscando hacia arriba): el qmldir /
  -- CMakeLists.txt más cercano manda; .git solo como fallback. Con .git
  -- primero, el root del repo pisaba el proyecto CMake/qmldir anidado.
  root_markers = { { 'qmldir', 'CMakeLists.txt' }, '.git' },
})

-- ── Servidores de configs/datos ──────────────────────────────────────────
-- Los schemas de json/yaml vienen de SchemaStore.nvim si está instalado
-- (lazy: se carga al requerirlo), así jsonls/yamlls validan contra los
-- esquemas reales de package.json, tsconfig, GitHub Actions, k8s, etc.

vim.lsp.config('jsonls', {
  cmd = { 'vscode-json-languageserver', '--stdio' },
  filetypes = { 'json', 'jsonc' },
  root_markers = { '.git' },
  settings = {
    json = json_settings,
  },
})

vim.lsp.config('yamlls', {
  cmd = { 'yaml-language-server', '--stdio' },
  filetypes = { 'yaml', 'yaml.ansible', 'yaml.dockercompose' },
  root_markers = { '.git' },
  settings = {
    yaml = yaml_settings,
  },
})

vim.lsp.config('taplo', {
  cmd = { 'taplo', 'lsp', 'stdio' },
  filetypes = { 'toml' },
  root_markers = { '.git' },
})

vim.lsp.config('rust_analyzer', {
  cmd = { 'rust-analyzer' },
  filetypes = { 'rust' },
  root_markers = { 'Cargo.toml', 'rust-project.json', '.git' },
})

vim.lsp.enable({
  'lua_ls', -- also $ brew install lua-language-server
  'clangd', -- also $ brew install llvm
  'pyright',
  'qmlls',
  'rust_analyzer', -- also $ rustup component add rust-analyzer
  -- configs/datos (instalar con: npm i -g vscode-json-languageserver
  -- yaml-language-server; taplo: cargo install taplo)
  'jsonls',
  'yamlls',
  'taplo',
})
