-- 2-space indent to match the tex-fmt config used for my CV; tex-fmt wraps at
-- 80, which the global colorcolumn already marks
vim.bo.tabstop = 2
vim.bo.shiftwidth = 2
vim.bo.softtabstop = 2
vim.bo.expandtab = true

-- prose: treesitter marks only text (not commands or arguments like labels)
-- as @spell; en_gb is the closest of the bundled regions to en-ZA
vim.wo[0][0].spell = true
vim.bo.spelllang = 'en_gb'

-- mini.surround: `sae` / `sac` wrap in an environment / command (prompting
-- for its name), `sde`/`sdc` delete and `sre`/`src` replace one
vim.b.minisurround_config = {
    custom_surroundings = {
        e = {
            input = {
                '\\begin%b{}.-\\end%b{}',
                '^\\begin%b{}%s*().-()%s*\\end%b{}$',
            },
            output = function()
                local env = require('mini.surround').user_input('Environment')
                if not env or env == '' then
                    return nil
                end
                return {
                    left = ('\\begin{%s}'):format(env),
                    right = ('\\end{%s}'):format(env),
                }
            end,
        },
        c = {
            input = { '\\%a+%*?%b{}', '^\\%a+%*?{().*()}$' },
            output = function()
                local cmd = require('mini.surround').user_input('Command')
                if not cmd or cmd == '' then
                    return nil
                end
                return { left = ('\\%s{'):format(cmd), right = '}' }
            end,
        },
    },
}

require('me.latex').attach(vim.api.nvim_get_current_buf())
