local pack = require('me.pack')

-- rustaceanvim configures the codelldb adapter itself (codelldb is on $PATH
-- via vscode-lldb), so this only needs the plugin and some maps
if not pack.add('mfussenegger', 'nvim-dap', { module = 'dap' }) then
    return
end

local dap = require('dap')
vim.keymap.set('n', '<F5>', dap.continue, { desc = 'Debug: Start/Continue' })
vim.keymap.set('n', '<F10>', dap.step_over, { desc = 'Debug: Step Over' })
vim.keymap.set('n', '<F11>', dap.step_into, { desc = 'Debug: Step Into' })
vim.keymap.set('n', '<F12>', dap.step_out, { desc = 'Debug: Step Out' })
vim.keymap.set(
    'n',
    '<leader>b',
    dap.toggle_breakpoint,
    { desc = 'Toggle [B]reakpoint' }
)
vim.keymap.set('n', '<leader>B', function()
    dap.set_breakpoint(vim.fn.input('Breakpoint condition: '))
end, { desc = 'Conditional [B]reakpoint' })
-- not under <leader>d, which would delay the diagnostic float map
vim.keymap.set('n', '<F9>', dap.repl.toggle, { desc = 'Debug: Toggle REPL' })
