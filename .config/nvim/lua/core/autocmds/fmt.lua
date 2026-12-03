-- Format Python with black (or ruff) on save: pyright no implementa
-- textDocument/formatting, así que sin esto Python nunca se formatea.
--
-- Se usa el primer formateador disponible en el PATH. La escritura es async
-- para no bloquear la UI; el buffer se vuelve a escribir cuando el proceso
-- termina. `vim.b[buf].fmt_queued` guarda contra la reentrancia del segundo
-- `:write` y DEBE ser buffer-scoped: el callback de `vim.system` corre en un
-- tick posterior, donde un `vim.b` suelto apuntaría al buffer actual y no
-- detendría la recursión.
local FLAG = "fmt_queued"

--- @type { exe: string, cmd: fun(exe: string, file: string): string[] }[]
local formatters = {
  {
    exe = "black",
    cmd = function(exe, file)
      return { exe, "-q", "--stdin-filename", file, "-" }
    end,
  },
  {
    exe = "ruff",
    cmd = function(exe, file)
      return { exe, "format", "--stdin-filename", file, "-" }
    end,
  },
}

--- Resuelve un ejecutable en el PATH o en ~/.local/bin (instalaciones
--- user-local sin tocar el PATH del sistema ni el de sesiones gráficas).
local function exepath(name)
  local path = vim.fn.exepath(name)
  if path ~= "" then
    return path
  end
  local fallback = vim.fs.joinpath(vim.fn.expand("~/.local/bin"), name)
  if vim.fn.executable(fallback) == 1 then
    return fallback
  end
end

--- Primer formateador instalado, junto con su ruta; nil si no hay ninguno.
local function detect_formatter()
  for _, formatter in ipairs(formatters) do
    local exe = exepath(formatter.exe)
    if exe then
      return formatter, exe
    end
  end
end

local function clear_flag(buf)
  if vim.api.nvim_buf_is_valid(buf) then
    vim.b[buf][FLAG] = false
  end
end

vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("my.fmt.python", { clear = true }),
  pattern = "*.py",
  callback = function(ev)
    local buf = ev.buf
    if vim.b[buf][FLAG] then
      return
    end

    local formatter, exe = detect_formatter()
    if not formatter then
      vim.notify_once(
        "No hay formateador de Python instalado (black o ruff): el archivo se guarda sin formatear.",
        vim.log.levels.WARN
      )
      return
    end

    local input = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n") .. "\n"
    local tick = vim.api.nvim_buf_get_changedtick(buf)
    vim.b[buf][FLAG] = true

    vim.system(
      formatter.cmd(exe, vim.api.nvim_buf_get_name(buf)),
      { stdin = input },
      function(out)
        if out.code ~= 0 or out.stdout == input then
          -- El callback de vim.system corre en un fast event: la API de
          -- buffers (y vim.notify) solo se puede tocar desde el loop
          -- principal, así que todo va dentro de vim.schedule.
          vim.schedule(function()
            clear_flag(buf)
            if out.code ~= 0 then
              vim.notify(
                ("Formateo Python falló (%s): %s"):format(formatter.exe, out.stderr or "error desconocido"),
                vim.log.levels.WARN
              )
            end
          end)
          return
        end

        vim.schedule(function()
          if not vim.api.nvim_buf_is_valid(buf) then
            return
          end

          local ok, err = pcall(function()
            -- Si el usuario siguió escribiendo mientras el formateador
            -- corría, aplicar el resultado pisaría esas ediciones: se
            -- descarta (el próximo :write reintentará).
            if vim.api.nvim_buf_get_changedtick(buf) ~= tick then
              return
            end

            local formatted = out.stdout:sub(1, -2)
            vim.api.nvim_buf_call(buf, function()
              -- `:undojoin` puede fallar (E790 tras un undo); no debe abortar
              -- el formateo ni dejar el flag bloqueado para siempre.
              pcall(vim.cmd, "undojoin")
              vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(formatted, "\n"))
              vim.cmd("write")
            end)
          end)

          clear_flag(buf)

          if not ok then
            vim.notify(
              ("Formateo Python falló al aplicar el resultado: %s"):format(err),
              vim.log.levels.ERROR
            )
          end
        end)
      end
    )
  end,
})
