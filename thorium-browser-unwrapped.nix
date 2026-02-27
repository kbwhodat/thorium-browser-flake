{
  appimageTools,
  fetchurl,
  lib,
  makeWrapper,
  stdenvNoCC,
  undmg,
  version,
  url,
  hash,
  ...
}:
if stdenvNoCC.hostPlatform.isLinux then
  appimageTools.wrapType2 {
    pname = "thorium-browser";
    inherit version;

    src = fetchurl {
      inherit url hash;
    };

    meta = {
      description = "Thorium Browser binary package";
      homepage = "https://thorium.rocks/";
      license = lib.licenses.bsd3;
      platforms = [ "x86_64-linux" ];
      mainProgram = "thorium-browser";
    };
  }
else
  stdenvNoCC.mkDerivation {
    pname = "thorium-browser-unwrapped";
    inherit version;

    src = fetchurl {
      inherit url hash;
    };

    nativeBuildInputs = [
      makeWrapper
      undmg
    ];

    sourceRoot = ".";

    unpackPhase = ''
      runHook preUnpack
      undmg "$src"
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall

      app="$(echo ./*.app)"

      mkdir -p "$out/Applications" "$out/bin"
      cp -R "$app" "$out/Applications/Thorium.app"

      makeWrapper \
        "$out/Applications/Thorium.app/Contents/MacOS/Thorium" \
        "$out/bin/thorium-browser"

      runHook postInstall
    '';

    meta = {
      description = "Thorium Browser binary package";
      homepage = "https://thorium.rocks/";
      license = lib.licenses.bsd3;
      platforms = lib.platforms.darwin;
      mainProgram = "thorium-browser";
    };
  }
