{
  lib,
  stdenv,
  rustPlatform,
  sqlite,
  installShellFiles,
  writableTmpDirAsHomeHook,
  pkg-config,
}:
let
  version = "0.3.0";
  src = lib.cleanSource ./.;
in
rec {
  default = rdict;

  rdict = rustPlatform.buildRustPackage {
    inherit version src;

    pname = "rdict";

    cargoLock = {
      lockFile = ./Cargo.lock;
    };

    buildAndTestSubdir = "./rdict-cli";

    buildInputs = [ sqlite ];

    nativeBuildInputs =
      lib.optionals (stdenv.buildPlatform.canExecute stdenv.hostPlatform) [
        installShellFiles
        writableTmpDirAsHomeHook
      ]
      ++ [
        pkg-config
      ];

    env = {
      LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";
    };

    postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      installShellCompletion --cmd rdict \
        --bash <("$out/bin/rdict" --completion bash) \
        --zsh <("$out/bin/rdict" --completion zsh) \
        --fish <("$out/bin/rdict" --completion fish)
    '';

    meta = {
      license = lib.licenses.mit;
      mainProgram = "rdict";
    };
  };

  rdict-telegram = rustPlatform.buildRustPackage {
    inherit version src;

    pname = "rdict-telegram";

    cargoLock = {
      lockFile = ./Cargo.lock;
    };

    buildInputs = [ sqlite ];

    nativeBuildInputs =
      lib.optionals (stdenv.buildPlatform.canExecute stdenv.hostPlatform) [
        writableTmpDirAsHomeHook
      ]
      ++ [
        pkg-config
      ];

    env = {
      LIBSQLITE3_SYS_USE_PKG_CONFIG = "1";
    };

    buildAndTestSubdir = "./rdict-telegram";

    meta = {
      license = lib.licenses.mit;
      mainProgram = "rdict-telegram";
    };
  };

  # TODO: rdict-iced
}
