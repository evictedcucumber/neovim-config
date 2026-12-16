{
  inputs = {
    my-nixpkgs.url = "github:evictedcucumber/nixpkgs";
    nixpkgs.follows = "my-nixpkgs/nixpkgs";
  };

  outputs = {
    nixpkgs,
    my-nixpkgs,
    ...
  }: let
    pkgs = import nixpkgs {
      system = "x86_64-linux";
      overlays = [my-nixpkgs.overlays.default];
    };
  in {
    devShells.x86_64-linux.default = pkgs.mkShell {
      packages = with pkgs; [
        alejandra
        bash-language-server
        just
        just-lsp
        lua-language-server
        nixd
        ruff
        rumdl
        shellcheck
        shfmt
        stylua
        tombi
        ty
        vscode-langservers-extracted
        yaml-language-server
      ];
    };
  };
}
