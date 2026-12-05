# craft-launcher-flake

A Nix flake that installs [ArtCraft Launcher](https://github.com/storytold/craft-launcher),
the entry point to the Craft App Suite (PhotoCraft, FilmCraft, WordCraft, and
future apps), as a regular Nix package on NixOS and Home Manager.

The launcher is taken from the official prebuilt `.tar.gz` releases, so every
runtime dependency it needs is declared by the flake and supplied from the Nix
store. Available for `x86_64-linux` and `aarch64-linux`.

## Contents

- [Why the launcher and not individual apps](#why-the-launcher-and-not-individual-apps)
- [Installation](#installation)
- [Usage](#usage)
- [Updating](#updating)
- [Repository layout](#repository-layout)
- [Acknowledgements](#acknowledgements)

## Why the launcher and not individual apps

The Craft App Suite moves fast, and packaging each app separately in Nix would
be a constant chase. This flake makes the launcher the single declarative entry
point instead:

- **One input, whole suite.** Adding the flake once lets you browse, install,
  and update every current and future Craft app through the launcher, without
  adding a package for each new release.
- **Pinned and auditable.** The launcher rarely changes, so the flake input can
  stay locked to a commit and hash. What lands on your system is exactly what
  you reviewed, and nothing updates behind your back.

One caveat is worth stating plainly: the launcher downloads the individual apps
as AppImages into your user directory. Those apps are not managed by Nix, and
they cannot currently be configured or installed declaratively from your system
configuration. This may change in the future.

## Installation

All three options below install the same package. Choose one.

### Option A: overlay

Add the flake input:

```nix
# flake.nix
inputs = {
  nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  craftlauncher.url = "github:Atlas-BES/craft-launcher-flake";
};

outputs = { self, nixpkgs, craftlauncher, ... }: {
  nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [ ./configuration.nix ];
  };
};
```

Then apply the overlay and install the package:

```nix
# configuration.nix
{ inputs, ... }: {
  nixpkgs.overlays = [ inputs.craftlauncher.overlays.default ];
  environment.systemPackages = [ pkgs.artcraft-launcher ];
}
```

### Option B: NixOS module

```nix
# in the host's modules list
inputs.craftlauncher.nixosModules.default
({ ... }: { programs.artcraft-launcher.enable = true; })
```

> **Note:** NixOS modules (`nixosModules.default`) belong in the host's
> `modules` or `imports` list, while overlays (`overlays.default`) belong in
> `nixpkgs.overlays`. Mixing them up results in "infinite recursion" errors.

### Option C: Home Manager module

For a per-user install that leaves the system configuration untouched:

```nix
# flake.nix
inputs = {
  craftlauncher.url = "github:Atlas-BES/craft-launcher-flake";
};

outputs = { self, nixpkgs, ... } @ inputs: {
  nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      home-manager.nixosModules.home-manager
      {
        home-manager.users.youruser.imports = [
          inputs.craftlauncher.homeManagerModules.default
          {
            # Put this wherever you install user apps
            programs.artcraft-launcher.enable = true;
          }
        ];
      }
    ];
  };
};
```

The Home Manager module adds the launcher and `appimage-run` to
`home.packages` for that user only. Desktop entries and icons from the user
profile are picked up by the desktop environment automatically.

### Rebuild

```sh
sudo nixos-rebuild switch --flake .#myhost
```

## Usage

After rebuilding, launch the app from your application menu as **ArtCraft
Launcher**, or run it from a terminal:

```sh
artcraft-launcher
```

`appimage-run` is required to run the Craft apps the launcher installs. The
NixOS module (Option B) installs it system-wide, the Home Manager module
(Option C) installs it per-user, and the package itself puts it on the
launcher's `PATH` through a wrapper. With the overlay (Option A), add
`pkgs.appimage-run` to `environment.systemPackages` yourself if other tooling
should see it on the system `PATH`.

### Try it without installing

```sh
nix run github:Atlas-BES/craft-launcher-flake
```

## Updating

The version and per-system hashes live in [`sources.nix`](sources.nix). Updates
are handled in two ways:

**Automatically.** The [`Update Version`](.github/workflows/update.yml) workflow
runs every day, checks the upstream GitHub releases, and opens a commit to
`sources.nix` with the new version, tag, and hashes when one is available. It
verifies the build before pushing, and can also be triggered manually from the
Actions tab.

**Manually.** Bump `version` and `tag` in `sources.nix`, refresh the hashes, and
verify:

```sh
nix build
nix flake check
```

## Repository layout

| Path | Purpose |
| --- | --- |
| `flake.nix` | Flake outputs: packages, overlays, NixOS and Home Manager modules |
| `sources.nix` | Release metadata: version, tag, URLs, and per-system hashes |
| `packages/artcraft-launcher.nix` | The package derivation |
| `modules/artcraft-launcher.nix` | NixOS module (`programs.artcraft-launcher`) |
| `modules/home-manager.nix` | Home Manager module (same options) |
| `overlays/default.nix` | Overlay exposing `pkgs.artcraft-launcher` |
| `.github/workflows/update.yml` | Daily automated version updates |

## Acknowledgements

- [ArtCraft Launcher](https://github.com/storytold/craft-launcher) by
  [Learning Machines LLC / storytold](https://github.com/storytold), licensed
  under MIT OR Apache-2.0 (see the launcher's bundled licenses)
