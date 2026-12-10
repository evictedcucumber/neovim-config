---@brief
---
--- https://github.com/ansible/vscode-ansible

---@type vim.lsp.Config
return {
    cmd = { 'ansible-language-server', '--stdio' },
    filetypes = { 'yaml.ansible' },
    -- runs ansible and ansible-lint, which load project plugins and config
    root_dir = require('me.trust').lsp_root({ 'ansible.cfg', '.ansible-lint' }),
}
