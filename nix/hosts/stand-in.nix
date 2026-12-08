# Stand-in for a host's hardware-configuration.nix before the machine is installed: just enough for the
# flake to evaluate (`nix flake check`). Never boot with it - the install writes the real file (nix/README.md).
{
  fileSystems."/" = {
    device = "/dev/disk/by-label/stand-in";
    fsType = "btrfs";
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/STAND-IN";
    fsType = "vfat";
  };
  nixpkgs.hostPlatform = "x86_64-linux";
  warnings = [ "hardware-configuration.nix is missing: using nix/hosts/stand-in.nix (cannot boot)" ];
}
