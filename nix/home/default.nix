# home-manager: links the dotfiles in stow/ into $HOME, like `stow` on Fedora - but the links point at the
# git checkout (mkOutOfStoreSymlink), not at a read-only copy in /nix/store: editing a file in the repo takes
# effect at once (Quickshell / Mango reload as before). A rebuild is needed only when a file or folder is
# added at a new place.
#
# Which links: the same as stow's "tree folding": every stow/<package> is walked, and a path is linked as a
# whole unless it is one of the shared folders below (then its entries are linked one by one). So
# ~/.config/quickshell is one link (new QML files just appear), ~/.local/share/applications/yazi.desktop one file.
{
  config,
  lib,
  pkgs,
  osConfig,
  ...
}:
let
  cfg = config.desktopBaseline;
  stowDir = ../../stow; # read at evaluation time, only to know the names
  live = path: config.lib.file.mkOutOfStoreSymlink "${cfg.repoPath}/stow/${path}";

  # folders several packages (or other programs) put things in: never linked as a whole
  shared = [
    ".config"
    ".config/environment.d" # home-manager writes 10-home-manager.conf here
    ".config/fontconfig" # and conf.d/ here
    ".config/systemd"
    ".config/systemd/user"
    ".local"
    ".local/bin"
    ".local/share"
    ".local/share/applications"
    ".local/share/themes"
  ];
  # links in the repo that point outside it (Fedora paths): what to use on NixOS instead
  external = {
    ".local/share/themes/adw-gtk3" = "${pkgs.adw-gtk3}/share/themes/adw-gtk3";
    ".local/share/themes/adw-gtk3-dark" = "${pkgs.adw-gtk3}/share/themes/adw-gtk3-dark";
  };

  # walk one package: { "<path in $HOME>" = { source = ...; }; ... }
  walk =
    pkg: rel:
    lib.concatMapAttrs (
      name: type:
      let
        path = if rel == "" then name else "${rel}/${name}";
      in
      # stow's default ignore list: a package's own README / LICENSE is not a dotfile
      if rel == "" && builtins.match "(README|LICENSE|COPYING).*" name != null then
        { }
      else if type == "directory" && lib.elem path shared then
        walk pkg path
      else if type == "symlink" then
        lib.optionalAttrs (external ? ${path}) { ${path}.source = external.${path}; }
      else
        { ${path}.source = live "${pkg}/${path}"; }
    ) (builtins.readDir (stowDir + "/${pkg}" + lib.optionalString (rel != "") "/${rel}"));

  packages = lib.attrNames (lib.filterAttrs (_: t: t == "directory") (builtins.readDir stowDir));

  # user services: the unit files stay in their modules (Fedora: `systemctl --user link` / install.sh)
  unit = path: live path;
in
{
  options.desktopBaseline.repoPath = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/.config/desktop-baseline";
    description = "Where this repo is checked out (the links point there).";
  };

  config = {
    home.stateVersion = osConfig.system.stateVersion;

    home.file = lib.foldl' (a: p: a // walk p "") { } packages // {
      # services started by Mango (exec_once: systemctl --user start ...) or by a timer
      ".config/systemd/user/quickshell.service".source = unit "quickshell/.config/quickshell/systemd/quickshell.service";
      ".config/systemd/user/wine-sni-bridge.service".source = unit "wine-sni-bridge/.config/wine-sni-bridge/systemd/wine-sni-bridge.service";
      ".config/systemd/user/bt-agent.service".source = unit "quickshell/.config/quickshell/systemd/bt-agent.service";
      ".config/systemd/user/default.target.wants/bt-agent.service".source = unit "quickshell/.config/quickshell/systemd/bt-agent.service";
    }
    // lib.concatMapAttrs (
      f: _:
      {
        ".config/systemd/user/${f}".source = unit "fuzzel-spotlight/.config/fuzzel-spotlight/systemd/${f}";
      }
      // lib.optionalAttrs (lib.hasSuffix ".timer" f) {
        ".config/systemd/user/timers.target.wants/${f}".source = unit "fuzzel-spotlight/.config/fuzzel-spotlight/systemd/${f}";
      }
    ) (builtins.readDir (stowDir + "/fuzzel-spotlight/.config/fuzzel-spotlight/systemd"));

    # fcitx5 rewrites its own files (a link would be replaced): copy the snapshot once, never over changes
    home.activation.fcitx5 = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ ! -e "$HOME/.config/fcitx5/profile" ]; then
        mkdir -p "$HOME/.config/fcitx5"
        cp -r "${cfg.repoPath}/snapshots/fcitx5/." "$HOME/.config/fcitx5/"
      fi
    '';
  };
}
