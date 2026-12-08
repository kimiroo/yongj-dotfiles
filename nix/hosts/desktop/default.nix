# Desktop: Ryzen 5 5600X (no iGPU) + RTX 4070 Ti SUPER, two monitors, LUKS + btrfs.
# hardware-configuration.nix (disks, LUKS, kernel modules) is written by `nixos-generate-config` at install
# time and committed here; until then a stand-in lets the flake evaluate (nix/README.md).
{ config, pkgs, ... }:
{
  imports = [
    (if builtins.pathExists ./hardware-configuration.nix then ./hardware-configuration.nix else ../stand-in.nix)
  ];

  networking.hostName = "yongj-desktop";

  # NVIDIA (Fedora: akmod-nvidia from RPM Fusion; here the driver build is part of the system build)
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    open = true; # RTX 40: NVIDIA's open kernel module is the recommended one
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # video decoding on the GPU through VA-API (Firefox, mpv) - never set up on Fedora (12-08).
  # Check: `vainfo` lists the NVIDIA driver; YouTube "Stats for nerds" av01 with low Firefox CPU.
  hardware.graphics = {
    enable = true;
    extraPackages = [ pkgs.nvidia-vaapi-driver ];
  };
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";
    MOZ_DISABLE_RDD_SANDBOX = "1"; # Firefox's decoder process must reach the GPU (nvidia-vaapi-driver README)
  };
}
