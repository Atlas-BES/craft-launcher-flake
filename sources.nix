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
  version = "0.20.4";
  tag = "v0.20.4";

  perSystem = {
    x86_64-linux.hash = "sha256-tkd2SlFLnzu37M1ts5OFNOmik6BE3whpNSYddlFDqmU=";
    aarch64-linux.hash = "sha256-tCGfIxB0JGEiL/wEKgKq2AqoRQzju55WcSOK4ZZk+qw=";
  };

  # URL template; `arch` is the tarball arch ("x86_64", "aarch64"), i.e. the
  # nix system string minus the "-linux" suffix.
  urlOf =
    arch: tag: version:
    "https://github.com/storytold/craft-launcher/releases/download/${tag}/artcraft-launcher-${version}-linux-${arch}.tar.gz";
}
