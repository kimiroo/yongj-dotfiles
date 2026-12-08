# The system part of desktop-baseline (Fedora: system/, docs/apps.md, docs/fonts.md, README 4.x).
# Machine-specific things (graphics, hostname, disks) are in ../hosts/<name>.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.desktopBaseline;
  repo = ../..;

  # fonts this repo asks for by name (docs/fonts.md): the same files as on Fedora (SHA-256 checked 12-08)
  pretendard-jp-variable = pkgs.pretendard-jp.overrideAttrs {
    pname = "pretendard-jp-variable";
    # nixpkgs installs only the static .otf (family "Pretendard JP"); we use the variable one
    installPhase = ''
      runHook preInstall
      install -Dm644 public/variable/PretendardJPVariable.ttf -t $out/share/fonts/truetype
      runHook postInstall
    '';
  };
  codexmono-ea-nerd = pkgs.stdenvNoCC.mkDerivation {
    pname = "codexmono-ea-nerd";
    version = "2026-08-18";
    src = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/kimiroo/yongj-custom-fonts/45672042602d3e5c6683aaa6c2571df21d14a72b/dst/codexmono/nerd/CodexMono-EA-Nerd.ttf";
      sha256 = "52031f977940f109489e9407fe960260663502cee1c3f705164f451757c7b44e";
    };
    dontUnpack = true;
    installPhase = "install -Dm644 $src $out/share/fonts/truetype/CodexMono-EA-Nerd.ttf";
  };

  # python3 for the repo's scripts (Quickshell scripts, bt-agent, wine-sni-bridge, kanshi, caffeine ...)
  python = pkgs.python3.withPackages (ps: [
    ps.dbus-python
    ps.pygobject3
    ps.xlib
  ]);

  # Fedora: /usr/local/bin/mango-session (system/usr/local/bin)
  mango-session = pkgs.writeShellScriptBin "mango-session" ''
    export XDG_SESSION_TYPE=wayland XDG_CURRENT_DESKTOP=mango XDG_SESSION_DESKTOP=mango
    export PATH="$HOME/.local/bin:$PATH"
    exec systemd-cat -t mango mango
  '';
  # Fedora: /usr/local/bin/greeter, the same script with the tools it calls on PATH
  greeter = pkgs.writeShellScript "greeter" ''
    export PATH=${
      lib.makeBinPath [
        pkgs.kanshi
        pkgs.wlr-randr
        pkgs.wlrctl
        pkgs.python3
        pkgs.quickshell
        pkgs.coreutils
      ]
    }:$PATH
    ${builtins.readFile (repo + "/system/usr/local/bin/greeter")}
  '';
in
{
  options.desktopBaseline.user = lib.mkOption {
    type = lib.types.str;
    description = "Login name of the desktop's user.";
  };

  config = {
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    nixpkgs.config.allowUnfree = true; # NVIDIA, Steam, Chrome

    # ---- boot: systemd-boot, menu 1 s at the firmware's best resolution (system/boot/efi/loader) ----
    boot.loader = {
      systemd-boot = {
        enable = true;
        consoleMode = "max";
        configurationLimit = 10;
      };
      timeout = 1;
      efi.canTouchEfiVariables = true;
    };
    boot.plymouth.enable = true;
    boot.kernelParams = [
      "quiet"
      "plymouth.use-simpledrm" # draw at once on the firmware screen (README: 8 s black screen with LUKS)
    ];

    # ---- basics ----
    networking.networkmanager.enable = true;
    systemd.services.NetworkManager-wait-online.enable = false; # 5 s at boot for nothing (README boot times)
    time.timeZone = "Asia/Seoul";
    i18n.defaultLocale = "en_US.UTF-8";
    users.users.${cfg.user} = {
      isNormalUser = true;
      shell = pkgs.zsh;
      extraGroups = [
        "wheel"
        "networkmanager"
        "i2c" # ddcutil (monitor brightness)
        "video"
      ];
    };
    programs.zsh.enable = true;

    # ---- session: greetd + the Quickshell greeter in cage -> mango-session (system/etc/greetd) ----
    programs.mango.enable = true; # Mango flake module: package, portals (wlr for screen sharing), polkit, XWayland
    services.greetd = {
      enable = true;
      settings = {
        terminal.vt = 1;
        default_session = {
          command = "systemd-cat -t greeter env QT_WAYLAND_DISABLE_WINDOWDECORATION=1 GREETER_SESSION=${mango-session}/bin/mango-session ${pkgs.cage}/bin/cage -s -- ${greeter}";
          user = "greeter";
        };
      };
    };
    # the greeter's screen; kanshi.conf / primary / background.png are copied by hand like on Fedora
    # (monitor-system / wallpaper set print the commands) - plain files next to it in /etc/greetd
    environment.etc."greetd/quickshell/shell.qml".source = repo + "/system/etc/greetd/quickshell/shell.qml";

    # ---- input: fcitx5 + Hangul (Mango starts it: exec_once in its config) ----
    i18n.inputMethod = {
      enable = true;
      type = "fcitx5";
      fcitx5 = {
        waylandFrontend = true;
        addons = [ pkgs.fcitx5-hangul ];
      };
    };

    # ---- services ----
    services.pipewire = {
      enable = true;
      pulse.enable = true;
    };
    hardware.bluetooth.enable = true;
    services.upower.enable = true; # bar battery (laptop)
    services.power-profiles-daemon.enable = true; # battery popup's power profiles (Fedora: tuned-ppd, same API)
    services.gvfs.enable = true; # phones (MTP), SMB shares in yazi
    services.udisks2.enable = true;
    hardware.i2c.enable = true;
    services.logind.settings.Login.HandlePowerKey = "suspend"; # system/etc/systemd/logind.conf.d
    services.flatpak.enable = true; # Bottles
    programs.steam.enable = true;

    # file search for the launcher (system/etc/updatedb.conf)
    services.locate = {
      enable = true;
      package = pkgs.plocate;
      pruneNames = [ ".snapshots" ];
      prunePaths = [
        "/tmp"
        "/media"
        "/dev"
        "/sys"
        "/proc"
        "/run"
        "/var/cache"
        "/var/spool"
        "/nix/store"
      ];
    };

    # snapshots (README 4.6). NixOS can boot an older generation anyway, so root matters less than on Fedora
    services.snapper = {
      configs.root = {
        SUBVOLUME = "/";
        TIMELINE_CREATE = false;
        NUMBER_LIMIT = "20";
        NUMBER_LIMIT_IMPORTANT = "10";
      };
      configs.home = {
        SUBVOLUME = "/home";
        ALLOW_USERS = [ cfg.user ];
        SYNC_ACL = true;
        TIMELINE_CREATE = true;
        TIMELINE_CLEANUP = true;
        TIMELINE_LIMIT_HOURLY = "24";
        TIMELINE_LIMIT_DAILY = "7";
        TIMELINE_LIMIT_WEEKLY = "0";
        TIMELINE_LIMIT_MONTHLY = "0";
        TIMELINE_LIMIT_QUARTERLY = "0";
        TIMELINE_LIMIT_YEARLY = "0";
      };
    };

    # ---- fonts (docs/fonts.md: the ones the config names + fallbacks; no default set) ----
    fonts = {
      enableDefaultPackages = false;
      packages = [
        pretendard-jp-variable
        codexmono-ea-nerd
        pkgs.font-awesome # 7
        pkgs.noto-fonts # Latin, symbols, math
        pkgs.noto-fonts-cjk-sans
        pkgs.noto-fonts-cjk-serif
        pkgs.noto-fonts-color-emoji
        pkgs.liberation_ttf
        pkgs.carlito
        pkgs.caladea
        pkgs.stix-two
      ];
    };

    # GObject typelibs (Gio for bt-agent, wine-sni-bridge) where python's gi finds them
    environment.pathsToLink = [
      "/lib/girepository-1.0"
      "/libexec" # mate-polkit agent (mango/scripts/polkit-agent looks in /run/current-system/sw/libexec)
    ];
    environment.sessionVariables.GI_TYPELIB_PATH = "/run/current-system/sw/lib/girepository-1.0";

    # ---- programs (docs/apps.md) ----
    environment.systemPackages = with pkgs; [
      python
      glib
      gobject-introspection
      # shell UI and its helpers
      quickshell
      ghostty
      swaybg
      cliphist
      wl-clipboard
      wtype
      jq
      grim
      slurp
      imagemagick
      libnotify
      swayidle
      wlopm
      kanshi
      wlr-randr
      xrandr
      wdisplays
      ddcutil
      wlrctl
      playerctl
      mate-polkit
      adw-gtk3
      bluez
      # shell
      zsh-autosuggestions
      zsh-syntax-highlighting
      fzf
      fastfetch
      starship
      yazi
      fd
      zoxide
      ffmpegthumbnailer
      # everyday
      firefox
      google-chrome
      neovim
      gh
      git
      htop
      btop
      android-tools
      cifs-utils
      samba
      libva-utils
    ];

    system.stateVersion = "26.11"; # set to the release installed from, then leave it
  };
}
