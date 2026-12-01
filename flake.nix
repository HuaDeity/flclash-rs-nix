{
  description = "FlClash RS desktop app built from source with the Concord core";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flclash-src = {
      url = "github:concord-net/FlClash/56a9cf9f9c3aec4bde3a5b50213233904930fed2";
      flake = false;
    };

    prism-ui-src = {
      url = "github:chen08209/prism_ui/cae9a43572bddb9b20b9350ef7fde3f434a758c7";
      flake = false;
    };

    concord-src = {
      url = "github:concord-net/concord/4d5893409d1aff1b7e068510190080052398dac1";
      flake = false;
    };

    concord = {
      url = "github:HuaDeity/concord-nix/cd80236a4e55f7dba2a56546fb88f28f78f42cc0";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.concord-src.follows = "concord-src";
    };
  };

  outputs =
    { nixpkgs, flclash-src, prism-ui-src, concord, ... }:
    {
      packages = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          flclash-rs = pkgs.callPackage ./package.nix {
            src = flclash-src;
            prismUiSrc = prism-ui-src;
            concordCore = concord.packages.${system}.concord;
            rustPlatform = pkgs.makeRustPlatform {
              inherit (pkgs.rustPackages_1_100) cargo rustc;
            };
          };
        in
        {
          inherit flclash-rs;
          default = flclash-rs;
        });
    };
}
