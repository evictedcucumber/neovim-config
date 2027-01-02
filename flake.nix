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
        lefthook
        lua-language-server
        nixd
        prettier
        rumdl
        shellcheck
        shfmt
        stylua
        tombi
        vscode-langservers-extracted
        yaml-language-server
      ];
      shellHook = "lefthook install >/dev/null";
    };
  };
}
