{
  description = "A website that provides a random fortune";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      flake-parts,
    }:
    (flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];
      perSystem =
        {
          lib,
          pkgs,
          system,
          ...
        }:
        {
          packages = rec {
            default = webfortune;
            webfortune = pkgs.buildGoModule {
              pname = "webfortune";
              version = "unstable-2026-11-03";
              src = self;
              vendorHash = "sha256-mjvfoNv1cHxMBrdfcMoatps9pppbtwB8J+iNUgKmXGI=";

              preBuild = ''
                ${pkgs.go}/bin/go tool templ generate
              '';
            };
          };
          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              go
              gopls
              gotools
              pre-commit
            ];
          };
        };
    });
}
