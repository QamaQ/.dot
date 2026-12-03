-- SchemaStore.nvim: catálogo de schemas JSON/YAML (package.json, tsconfig,
-- GitHub Actions, k8s...). Solo lo consumen jsonls/yamlls desde features/lsp/servers.lua
-- con require('schemastore'); se deja como lazy para que no cargue nunca en el
-- camino crítico (el require lo dispara lazy.nvim al primer archivo json/yaml).
return {
	"b0o/SchemaStore.nvim",
	lazy = true,
}
