-- nvim --clean --headless -l tests/ledger_spec.lua
local root = vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, 'S').source:sub(2)))
package.path = root .. '/lua/?.lua;' .. package.path

local ledger = require('me.ledger')

local problem = ledger._parse_hledger(table.concat({
    'hledger: Error: /home/u/ledger/main.journal:12:5:',
    '12 | 2024-01-01 shop',
    '   |     expenses:food  1 x',
    '   |     ^',
    'Could not parse the amount',
}, '\n'))
assert(problem.file == '/home/u/ledger/main.journal')
assert(problem.lnum == 12 and problem.col == 5)
assert(problem.message == 'Could not parse the amount')

problem = ledger._parse_hledger('/home/u/2024:2024/main.journal:3:\nbad')
assert(problem.file == '/home/u/2024:2024/main.journal')
assert(problem.lnum == 3 and problem.col == 1)

problem = ledger._parse_hledger(table.concat({
    '/l/a.journal:7-8:',
    '7 | x',
    'First line',
    'continues here',
    '',
    'Hint: try this',
}, '\n'))
assert(problem.lnum == 7)
assert(problem.message == 'First line continues here\n\nHint: try this')

local amounts = ledger._parse_amounts(
    'a/2024:5.journal:42: bad amount\nnoise\n/abs/b.journal:1: oops\n',
    '/l'
)
assert(#amounts == 2)
assert(amounts[1].file == '/l/a/2024:5.journal' and amounts[1].lnum == 42)
assert(amounts[1].message == 'bad amount')
assert(amounts[2].file == '/abs/b.journal' and amounts[2].message == 'oops')

assert(ledger._parse_hledger('') == nil)
assert(#ledger._parse_amounts('', '/l') == 0)

assert(ledger._failure_message(' boom\n', 1) == 'boom')
assert(ledger._failure_message('', 124) == 'timed out')
assert(ledger._failure_message('', 3) == 'exited with code 3')

print('ok')
