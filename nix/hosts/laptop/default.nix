# Laptop: Samsung 950XEE - Intel iGPU (OLED panel) + an unused Intel Arc dGPU, battery.
# The same fixes as on Fedora (docs/new-machine.md, system/etc/udev, docs/apps.md "Intel 영상").
# hardware-configuration.nix: written by `nixos-generate-config` at install time (nix/README.md).
{ pkgs, ... }:
{
  imports = [
    (if builtins.pathExists ./hardware-configuration.nix then ./hardware-configuration.nix else ../stand-in.nix)
  ];

  networking.hostName = "yongj-laptop"; # change to the laptop's name

  # OLED brightness: force Intel's DPCD backlight (=1 is reported not to work)
  boot.kernelParams = [ "i915.enable_dpcd_backlight=3" ];

  # let the idle Arc dGPU power off (~7-8 W on battery): system/etc/udev/rules.d
  services.udev.extraRules = builtins.readFile ../../../system/etc/udev/rules.d/90-desktop-baseline-dgpu-pm.rules;

  # video decoding: the full Intel media driver (AV1 for YouTube); nixpkgs' intel-media-driver is the full one
  hardware.graphics = {
    enable = true;
    extraPackages = [ pkgs.intel-media-driver ];
  };
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";
}
