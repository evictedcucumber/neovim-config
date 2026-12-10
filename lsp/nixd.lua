---@brief
---
--- https://github.com/nix-community/nixd

-- option completion/hover for NixOS and home-manager (a NixOS module in that
-- flake) from ~/repos/nixos-config
local flake = vim.fs.normalize('~/repos/nixos-config')
local nixd = { formatting = { command = { 'alejandra' } } }
if vim.uv.fs_stat(flake .. '/flake.nix') then
    local get_flake = ('(builtins.getFlake %q)'):format(flake)
    local host = ('%s.nixosConfigurations.%q'):format(
        get_flake,
        vim.fn.hostname()
    )
    nixd.nixpkgs = { expr = ('import %s.inputs.nixpkgs { }'):format(get_flake) }
    nixd.options = {
        nixos = { expr = host .. '.options' },
        ['home-manager'] = {
            expr = host .. '.options.home-manager.users.type.getSubOptions [ ]',
        },
    }
end

---@type vim.lsp.Config
return {
    cmd = { 'nixd' },
    filetypes = { 'nix' },
    -- evaluates the project's Nix code
    root_dir = require('me.trust').lsp_root({ 'flake.nix', '.git' }),
    settings = { nixd = nixd },
}
