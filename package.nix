{
  src,
  prismUiSrc,
  concordCore,
  lib,
  flutter350,
  rustPlatform,
  runCommand,
  fetchurl,
  gtk3,
  glib,
  libx11,
  libayatana-appindicator,
  sqlite,
  pkg-config,
  autoPatchelfHook,
  makeDesktopItem,
  copyDesktopItems,
}:

let
  pname = "flclash-rs";
  version = "0.9.5-rs.2.1";
  tag = "v0.9.5-rs.2+1";
  appSrc = runCommand "${pname}-source" { } ''
    mkdir -p "$out"
    cp -R --no-preserve=mode ${src}/. "$out/"
    mkdir -p "$out/plugins/prism_ui"
    cp -R ${prismUiSrc}/. "$out/plugins/prism_ui/"
  '';
  core = concordCore.overrideAttrs (old: {
    pname = "flclash-concord-core";
    version = "0.1.0-pre-2026-11-25";
    __intentionallyOverridingVersion = true;
    env = old.env // {
      CONCORD_PRODUCT_NAME = "FlClash";
    };
  });
  corePath = "${core}/bin/concord";
  caBundle = fetchurl {
    url = "https://curl.se/ca/cacert-2026-09-25.pem";
    hash = "sha256-pBtdNWrql6Up/ifg9zFtL52UbXWSdHbPnPG5BjfQBQU=";
  };

  helper = rustPlatform.buildRustPackage {
    pname = "flclash-rs-helper";
    inherit version src;
    sourceRoot = "source/services/helper";
    cargoLock.lockFile = "${src}/services/helper/Cargo.lock";
    preBuild = ''
      export CORE_NAME=FlClashCore
      export CORE_SHA256="$(sha256sum ${corePath} | cut -d ' ' -f1)"
    '';
    postInstall = ''
      mv "$out/bin/helper" "$out/bin/FlClashHelperService"
    '';
    doCheck = false;
  };

  rustApi = rustPlatform.buildRustPackage {
    pname = "flclash-rs-rust-api";
    inherit version src;
    sourceRoot = "source/plugins/rust_api/rust";
    cargoLock.lockFile = "${src}/plugins/rust_api/rust/Cargo.lock";
    nativeBuildInputs = [ pkg-config ];
    buildInputs = [ glib gtk3 libx11 ];
    installPhase = ''
      runHook preInstall
      library="$(find target -path '*/release/librust_api.so' -print -quit)"
      install -Dm755 "$library" "$out/lib/librust_api.so"
      runHook postInstall
    '';
    doCheck = false;
  };

  pubspecLock = lib.importJSON ./pubspec.lock.json;
in
flutter350.buildFlutterApplication {
  inherit pname version;
  # The Dart package config reads path dependencies before unpacking the app.
  src = appSrc;

  pubspecLock = pubspecLock // {
    sdks = pubspecLock.sdks // {
      dart = ">=3.10.0 <4.0.0";
    };
  };
  customSourceBuilders = {
    # The application uses the SQLite library from Nixpkgs.
    sqlite3 = { src, ... }: src;
    # These versions no longer contain the CMake files expected by Nixpkgs.
    sqlite3_flutter_libs = { src, ... }: src;
    sqlcipher_flutter_libs = { src, ... }: src;
  };

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
  ];
  buildInputs = [ gtk3 libx11 libayatana-appindicator ];
  runtimeDependencies = [ sqlite ];
  flutterBuildFlags = [
    "--dart-define=APP_ENV=pre"
    "--dart-define=RELEASE_TAG=${tag}"
    "--build-name=0.9.5"
    "--build-number=2026112511"
  ];

  postPatch = ''
    install -Dm644 ${caBundle} concord/assets/ca-certificates.crt

    # The native artifacts come from the Nix Rust builds above.
    substituteInPlace pubspec.yaml \
      --replace-fail "      build_assets: true" "      build_assets: false" \
      --replace-fail '  user_defines:' $'  user_defines:\n    sqlite3:\n      source: system'
  '';

  preBuild = ''
    mkdir -p libclash/linux
    install -m755 ${corePath} libclash/linux/FlClashCore
    install -m755 ${helper}/bin/FlClashHelperService libclash/linux/FlClashHelperService
    printf '{"coreSha256":"%s"}\n' "$(sha256sum ${corePath} | cut -d ' ' -f1)" \
      > libclash/linux/manifest.json
  '';

  postInstall = ''
    bundle="$out/app/${pname}"
    install -Dm755 ${rustApi}/lib/librust_api.so "$bundle/lib/librust_api.so"
    rm "$out/bin/FlClashCore" "$out/bin/FlClashHelperService" "$out/bin/manifest.json"
    install -Dm644 assets/images/icon.png "$out/share/pixmaps/flclash-rs.png"
  '';

  # Flutter resolves the bridge by its bare library name.
  extraWrapProgramArgs = ''--suffix LD_LIBRARY_PATH : "$out/app/${pname}/lib"'';

  postPhases = [ "finalizeBundle" ];
  finalizeBundle = ''
    bundle="$out/app/${pname}"
    # The helper checks the exact bytes of the core. The original bundled
    # executable already has its Nix interpreter and runtime paths.
    install -m755 ${corePath} "$bundle/FlClashCore"
    test -x "$bundle/FlClashHelperService"
    test -f "$bundle/lib/librust_api.so"
    printf '{"coreSha256":"%s"}\n' "$(sha256sum "$bundle/FlClashCore" | cut -d ' ' -f1)" \
      | cmp - "$bundle/manifest.json"
    "$bundle/FlClashCore" run --help >/dev/null
    ln -s FlClash-rs "$out/bin/flclash-rs"
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "com.follow.clash.rs";
      desktopName = "FlClash RS";
      exec = "flclash-rs";
      icon = "flclash-rs";
      categories = [ "Network" ];
      startupWMClass = "com.follow.clash.rs";
    })
  ];

  passthru = { inherit core helper rustApi; };

  meta = {
    description = "FlClash desktop proxy client with the Concord core";
    homepage = "https://github.com/concord-net/FlClash";
    license = lib.licenses.gpl3Only;
    mainProgram = "flclash-rs";
    platforms = [ "x86_64-linux" "aarch64-linux" ];
  };
}
