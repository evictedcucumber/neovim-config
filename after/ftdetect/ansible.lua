vim.filetype.add({
    pattern = {
        ['.*/playbooks/.*%.ya?ml'] = 'yaml.ansible',
        ['.*/inventory/.*%.ya?ml'] = 'yaml.ansible',
        ['.*/group_vars/.*%.ya?ml'] = 'yaml.ansible',
        ['.*/host_vars/.*%.ya?ml'] = 'yaml.ansible',
        ['.*/roles/.*%.ya?ml'] = 'yaml.ansible',
    },
})
