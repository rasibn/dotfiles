# Hex voice dictation, prebuilt Linux release (the flake's own package compiles
# from source, which takes too long). Desktop file and icons come from the hex
# flake input's source; the wrapper mirrors upstream's nix/package.nix.
# To update: get the file URL with
#   curl -s https://anoma.ly/release/hex/desktop/stable/linux-x64 -o /dev/null -w '%{redirect_url}\n'
# then bump version + url and run  nix-prefetch-url <url>  and
#   nix hash convert --hash-algo sha256 --to sri <hash>
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  symlinkJoin,
  hexSrc,
  openssl,
  vulkan-loader,
  openblas,
  alsa-lib,
  alsa-plugins,
  pipewire,
  libva,
  wayland,
  libxkbcommon,
  fontconfig,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  curl,
  wl-clipboard,
  wtype,
  ffmpeg-headless,
}: let
  alsaPlugins = symlinkJoin {
    name = "hex-alsa-plugins";
    paths = ["${pipewire}/lib/alsa-lib" "${alsa-plugins}/lib/alsa-lib"];
  };
in
  stdenv.mkDerivation {
    pname = "hex";
    version = "3.5.2";

    src = fetchurl {
      url = "https://anoma.ly/release/hex/files/4e066beb87f2bcd91252243749662ec9c9e92d7826147289bd2efc2f3836731a/hex";
      hash = "sha256-TgZr64fyvNkSUiQ3SWYuycnpLXgmFHKJvS78Lzg2cxo=";
    };

    dontUnpack = true;
    dontStrip = true;

    nativeBuildInputs = [autoPatchelfHook makeWrapper];
    buildInputs = [stdenv.cc.cc.lib openssl vulkan-loader libxkbcommon alsa-lib];

    installPhase = ''
      runHook preInstall
      install -Dm755 $src $out/bin/hex
      install -Dm644 ${hexSrc}/packaging/anomaly.hex.desktop $out/share/applications/anomaly.hex.desktop
      substituteInPlace $out/share/applications/anomaly.hex.desktop --replace-fail '@HEX_BIN@' "$out/bin/hex"
      mkdir -p $out/share/icons
      cp -R ${hexSrc}/packaging/linux/icons/hicolor $out/share/icons/hicolor
      runHook postInstall
    '';

    postFixup = ''
      wrapProgram $out/bin/hex \
        --prefix PATH : ${lib.makeBinPath [curl wl-clipboard wtype ffmpeg-headless]} \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [
        vulkan-loader
        openblas
        alsa-lib
        wayland
        libxkbcommon
        fontconfig
        libxcb
        libx11
        libxcursor
        libxi
        pipewire
        libva
      ]} \
        --set ALSA_PLUGIN_DIR ${alsaPlugins}
    '';

    meta = {
      description = "Hex local-first voice dictation (prebuilt)";
      homepage = "https://anoma.ly/hex/";
      license = lib.licenses.mit;
      mainProgram = "hex";
      platforms = ["x86_64-linux"];
    };
  }
