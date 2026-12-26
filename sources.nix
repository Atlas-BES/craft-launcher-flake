# Release metadata for the upstream prebuilt binaries.
#
# The flake installs ArtCraft Launcher from the official .tar.gz releases of
# https://github.com/storytold/craft-launcher. One tarball per supported
# architecture.
#
# To update: bump `version`, then refresh each hash from the release's
# SHA256SUMS.txt:
#   nix hash convert --to base64 --hash-algo sha256 <hex-digest>
{
  version = "0.21.3";
  tag = "v0.21.3";

  perSystem = {
    x86_64-linux.hash = "sha256-26LcQ5uVQQUBgy2sEneiLxaUwzPYCpdSieV1C+Il3sk=";
    aarch64-linux.hash = "sha256-cJe2pb/g4LoG6rc02Lkk0/snW9ev0NMF7EX+2Jm3zu4=";
  };

  # URL template; `arch` is the tarball arch ("x86_64", "aarch64"), i.e. the
  # nix system string minus the "-linux" suffix.
  urlOf =
    arch: tag: version:
    "https://github.com/storytold/craft-launcher/releases/download/${tag}/artcraft-launcher-${version}-linux-${arch}.tar.gz";
}
