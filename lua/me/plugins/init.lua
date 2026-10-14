-- order matters: colourscheme first (statusline/snacks highlights need its
-- palette), snacks/mini before the plugins using them, blink and dap before rust
require('me.plugins.colourscheme')
require('me.plugins.mini')
require('me.plugins.snacks')
require('me.plugins.treesitter')
require('me.plugins.lazydev')
require('me.plugins.blink')
require('me.plugins.conform')
require('me.plugins.which-key')
require('me.plugins.dap')
require('me.plugins.lang.markdown')
require('me.plugins.lang.rust')
require('me.plugins.lang.ledger')
