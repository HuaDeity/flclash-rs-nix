{
  description = "FlClash RS desktop app with the Concord core";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      release = "v0.9.5-rs.2%2B1";
      version = "0.9.5-rs.2.1";
      builds = {
        x86_64-linux = {
          arch = "amd64";
          hash = "sha256-og7RHF/s0r8Wzr41t71PGC+9wRpze4xW5V+WxyeW1sI=";
        };
        aarch64-linux = {
          arch = "arm64";
          hash = "sha256-63udHBr/nFYNLvvyh8glOkx/25tirl/shMb/TYxP1J4=";
        };
      };
    in {
      packages = builtins.mapAttrs (system: build:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          desktopItem = pkgs.makeDesktopItem {
            name = "flclash-rs";
            desktopName = "FlClash RS";
            exec = "flclash-rs";
            icon = "network-proxy";
            categories = [ "Network" ];
          };
          flclash-rs = pkgs.appimageTools.wrapType2 {
            pname = "flclash-rs";
            inherit version;
            src = pkgs.fetchurl {
              url = "https://github.com/concord-net/FlClash/releases/download/${release}/FlClash-${version}-linux-${build.arch}.AppImage";
              inherit (build) hash;
            };
            extraPkgs = p: [ p.libayatana-appindicator ];
            extraInstallCommands = ''
              mkdir -p "$out/share/applications"
              ln -s ${desktopItem}/share/applications/flclash-rs.desktop "$out/share/applications/"
            '';
            meta = {
              description = "FlClash desktop proxy client with the Concord core";
              homepage = "https://github.com/concord-net/FlClash";
              mainProgram = "flclash-rs";
              platforms = builtins.attrNames builds;
            };
          };
        in {
          inherit flclash-rs;
          default = flclash-rs;
        }) builds;
    };
}
