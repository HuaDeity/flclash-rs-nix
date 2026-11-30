# FlClash RS for Nix

This flake wraps the official [FlClash RS v0.9.5-rs.2+1 AppImage](https://github.com/concord-net/FlClash/releases/tag/v0.9.5-rs.2%2B1) for x86-64 and ARM64 Linux. FlClash RS ships with Concord. The downloads are pinned by their published SHA-256 hashes.

## Run

```sh
nix run github:HuaDeity/flclash-rs-nix
```

Run `nix profile install github:HuaDeity/flclash-rs-nix` to install the app and desktop launcher, or use `packages.<system>.flclash-rs` from this flake as an input in a Nix configuration. Flakes and the Nix command must be enabled.

The wrapper packages the GUI and its bundled core. TUN mode requires a separately configured privileged helper on NixOS.
