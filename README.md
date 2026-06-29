# droidspaces-turnip-nix

Nix package and NixOS module for using the
[mesa-for-android-container](https://github.com/lfdevs/mesa-for-android-container)
Turnip build inside Droidspaces Android containers.

This packages the upstream `debian_trixie_arm64` release tarball and rewrites
the Vulkan ICD so it points at the Nix store path instead of `/usr/lib`.

## Usage

Add the flake input:

```nix
inputs.nix-turnip.url = "github:EdupugantiAkhil/droidspaces-turnip-nix";
```

Import the module on the Droidspaces NixOS host:

```nix
{
  imports = [
    inputs.nix-turnip.nixosModules.droidspaces-turnip
  ];

  services.droidspacesTurnip = {
    enable = true;
    users = [ "akhil" ];
  };
}
```

The module enables `hardware.graphics`, installs the Android-container Turnip
build as `/run/opengl-driver`, sets the KGSL Mesa environment variables, and
adds configured users to `droidspaces-gpu`, `render`, and `video`.

For devices where the Android GPU group differs, override the group options:

```nix
services.droidspacesTurnip = {
  enable = true;
  users = [ "akhil" ];
  gpuGroup = "droidspaces-gpu";
  gpuGroupGid = 786;
  extraGroups = [ "render" "video" ];
};
```

The package can also be used directly:

```sh
nix build .#mesa-for-android-container
```

## Droidspaces

In Droidspaces, enable GPU access and Termux:X11, and disable VirGL when using
Turnip directly.
