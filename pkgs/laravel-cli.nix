# Laravel's Rust CLI (https://laravel.com/rust/docs/installation), not in nixpkgs
# (nixpkgs `laravel` is the old PHP installer). Bump version + hash to update.
{ stdenvNoCC, fetchurl }:
stdenvNoCC.mkDerivation rec {
  pname = "laravel-cli";
  version = "0.5.5";
  src = fetchurl {
    url = "https://github.com/laravel/cli-releases/releases/download/v${version}/laravel-cli-aarch64-apple-darwin.tar.xz";
    hash = "sha256-aEprg5UKiAaFa4QvRMhozmwBGRgEn3wDfiqHKJZZSIo=";
  };
  installPhase = "install -Dm755 laravel $out/bin/laravel";
}
