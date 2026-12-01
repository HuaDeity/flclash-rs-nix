# FlClash RS for Nix

This flake builds [FlClash RS v0.9.5-rs.2+1](https://github.com/concord-net/FlClash/tree/v0.9.5-rs.2%2B1) from source for x86-64 and ARM64 Linux. The Flutter application, Concord core, Linux helper, and Rust bridge are built by Nix. The source pins include the exact Concord and Prism UI revisions used by the upstream release.

## Run

```sh
nix run github:HuaDeity/flclash-rs-nix
```

Use `nix profile install github:HuaDeity/flclash-rs-nix` to install the app and desktop launcher. If you use this flake as an input, its package is available as `packages.<system>.flclash-rs`.

The first build compiles the Rust components and can take several minutes. The bundle includes the Linux helper. TUN mode on NixOS requires configuring its privileged service separately.
