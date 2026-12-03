-- Terminal inferior: se abre en un split con el 30% del alto.
-- Se controla con <C-t> (ver core/keymaps.lua).

local M = {}

local state = {
  buf = nil,
  win = nil,
}

--- ¿Sigue vivo el proceso del terminal de `buf`?
local function is_running(buf)
  if not (buf and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "terminal") then
    return false
  end
  local job = vim.b[buf].terminal_job_id
  if not job then
    return false
  end
  -- timeout 0: -1 si el job sigue vivo, código de salida si ya terminó.
  return vim.fn.jobwait({ job }, 0)[1] == -1
end

local function open_window(buf)
  vim.cmd("botright split")
  state.win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(state.win, buf)
  vim.api.nvim_win_set_height(state.win, math.floor(vim.o.lines * 0.3))
end

function M.open()
  -- La ventana ya está visible: enfocar, o relanzar el shell si murió.
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_set_current_win(state.win)
    if is_running(state.buf) then
      return
    end
    local old = state.buf
    state.buf = nil
    vim.cmd("terminal")
    state.buf = vim.api.nvim_get_current_buf()
    if old and old ~= state.buf and vim.api.nvim_buf_is_valid(old) then
      pcall(vim.api.nvim_buf_delete, old, { force = true })
    end
    vim.cmd("startinsert")
    return
  end

  -- Buffer vivo pero sin ventana (se cerró el split): reutilizarlo.
  if is_running(state.buf) then
    open_window(state.buf)
    vim.cmd("startinsert")
    return
  end

  -- Buffer muerto o inexistente: terminal nuevo.
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    pcall(vim.api.nvim_buf_delete, state.buf, { force = true })
  end
  state.buf = vim.api.nvim_create_buf(false, true)
  open_window(state.buf)
  vim.cmd("terminal")
  state.buf = vim.api.nvim_get_current_buf()
  vim.cmd("startinsert")
end

function M.close()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    vim.api.nvim_win_close(state.win, true)
    state.win = nil
  end
end

function M.toggle()
  if state.win and vim.api.nvim_win_is_valid(state.win) then
    M.close()
  else
    M.open()
  end
end

function M.send(cmd)
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    local channel = vim.bo[state.buf].channel
    if channel and channel > 0 then
      pcall(vim.api.nvim_chan_send, channel, cmd .. "\n")
    end
  end
end

return M
