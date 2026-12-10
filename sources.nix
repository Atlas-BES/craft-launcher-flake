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
  version = "0.20.9";
  tag = "v0.20.9";

  perSystem = {
    x86_64-linux.hash = "sha256-/miKKxgDvYW/EFdMSYUkPd/KnaU+gAkA4h87hg5rIy0=";
    aarch64-linux.hash = "sha256-EF0hCMDzseEEnlNsDBR72w4/UoTDZVOYnohzkw1J7D8=";
  };

  # URL template; `arch` is the tarball arch ("x86_64", "aarch64"), i.e. the
  # nix system string minus the "-linux" suffix.
  urlOf =
    arch: tag: version:
    "https://github.com/storytold/craft-launcher/releases/download/${tag}/artcraft-launcher-${version}-linux-${arch}.tar.gz";
}
