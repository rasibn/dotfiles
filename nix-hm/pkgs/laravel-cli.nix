# Laravel CLI (Rust, github.com/laravel/cli-releases).
# Uses the static musl build so it runs on NixOS without patching.
# To update: bump version, then run
#   nix-prefetch-url <url>  and  nix hash convert --hash-algo sha256 --to sri <hash>
{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation rec {
  pname = "laravel-cli";
  version = "0.4.0";

  src = fetchurl {
    url = "https://github.com/laravel/cli-releases/releases/download/v${version}/laravel-cli-x86_64-unknown-linux-musl.tar.xz";
    hash = "sha256-f+2cYg7uAHkxE67BZV30ZJWBczeXBFNA/yU47wOejkc=";
  };

  installPhase = ''
    install -Dm755 laravel $out/bin/laravel
  '';

  meta = {
    description = "Laravel CLI";
    homepage = "https://github.com/laravel/cli-releases";
    mainProgram = "laravel";
    platforms = ["x86_64-linux"];
  };
}
