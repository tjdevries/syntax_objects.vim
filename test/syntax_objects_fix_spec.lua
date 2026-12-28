local so = require('syntax_objects.init')
local eq = assert.are.same

local function setup_vim_buf(lines)
  vim.cmd('syntax on')
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_set_current_buf(buf)
  vim.bo[buf].filetype = 'vim'
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.cmd('syntax sync fromstart')
  return buf
end

describe('syntax_objects fixes', function()
  it('preserves check_trans across table.copy in get_group', function()
    setup_vim_buf({ 'let myvar = "hello world"' })
    local pos = so.get_group('statement', { check_trans = true }, 1, 1)
    eq({ start = { line = 1, col = 1 }, finish = { line = 1, col = 3 } }, pos)
  end)

  it('does not skip a single-character separator when ignore_current is true', function()
    setup_vim_buf({ 'let a=b' })
    local pos = so.get_group('vimvar', { ignore_current = true, direction = 1 }, 1, 5)
    eq({ start = { line = 1, col = 7 }, finish = { line = 1, col = 7 } }, pos)
  end)

  it('preserves all original vader test expectations', function()
    setup_vim_buf({ 'let myvar = "hello world"' })
    eq({ 'vimlet' }, so.get_groups_at_position(1, 1))
    eq({ start = { line = 1, col = 1 }, finish = { line = 1, col = 3 } }, so.get_group('vimLet', {}, 1, 1))
    eq({ start = { line = 1, col = 5 }, finish = { line = 1, col = 9 } }, so.get_group('vimVar', {}, 1, 7))
    eq({ start = { line = 1, col = 5 }, finish = { line = 1, col = 9 } }, so.get_group('vimVar', { direction = -1 }, 1, 25))
    eq({ start = { line = 1, col = 1 } }, so.get_group('vimlet', { direction = -1, fast = 'start' }, 1, 25))
  end)
end)
