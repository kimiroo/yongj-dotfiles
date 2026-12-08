# desktop-baseline on NixOS (draft, 12-08): the same desktop as the Fedora setup in this repo.
#   Nix does packages and the system (what system/ and docs/apps.md do on Fedora);
#   the dotfiles stay plain files in stow/ and are linked live by home-manager (nix/home) - edit, save, done,
#   no rebuild (rebuild only when a link or a package is added).
# Install / use: nix/README.md.   Hosts: desktop (NVIDIA), laptop (Intel).
{
  description = "desktop-baseline: Mango + Quickshell desktop";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Mango from its own flake: nixpkgs has it too (programs.mango) but older (0.19.4 on 12-08; Fedora runs 0.19.10)
    mango = {
      url = "github:mangowm/mango/0.19.12";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, mango, ... }@inputs:
    let
      # the one account this desktop is for (login name); everything else uses $HOME / this option
      user = "yongj";
      host =
        name:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            mango.nixosModules.mango
            home-manager.nixosModules.home-manager
            ./nix/modules/system.nix
            ./nix/hosts/${name}
            {
              desktopBaseline.user = user;
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.${user} = import ./nix/home;
              };
            }
          ];
        };
    in
    {
      nixosConfigurations = {
        desktop = host "desktop";
        laptop = host "laptop";
      };
    };
}
