{
  pkgs,
  unstable,
  ...
}: {
  imports = [
    ./programs/appearance.nix
    ./programs/git.nix
    ./programs/alacritty.nix
    ./programs/fish.nix
    ./programs/neovim.nix
    ./programs/waybar.nix
    ./programs/shikane.nix
    ./programs/sway.nix
    ./programs/swaync.nix
    ./programs/swaylock.nix
    ./programs/rofi.nix
    ./programs/keepassxc.nix
    ./programs/thunderbird.nix
    # ./programs/auto-cpu.nix # Read the comment in the file.
  ];

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "mia";
  home.homeDirectory = "/home/mia";

  # You should not change this value, even if you update Home Manager. If you do

  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "24.05"; # Please read the comment before changing.

  home.packages = with pkgs; [
    mariadb

    # Desktop applications and tools
    nautilus
    thunar
    baobab
    galculator
    feh
    networkmanagerapplet
    pavucontrol
    pwvucontrol
    rofi
    nwg-displays
    unstable.shikane
    unstable.swayosd
    autotiling
    sway-audio-idle-inhibit
    swayidle
    woomer
    wl-clipboard
    wl-mirror
    wayfreeze
    grim
    slurp
    satty
    hyprpicker
  ];

  services.gnome-keyring = {
    enable = true;
    components = ["secrets" "ssh" "pkcs11"];
  };

  home.file.".mozilla/firefox/mia/chrome/".source = let
    cascade = pkgs.callPackage ./src/cascade/cascade.nix {};
  in "${cascade}";

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/mia/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    # EDITOR = "emacs";
  };

  # systemd.user = {
  #   services.matteo-syncthing = {
  #     Unit = {
  #       Description = "Syncthing Dir Change Checker";
  #     };
  #
  #     Service = {
  #       Type = "oneshot";
  #       ExecStart = "${pkgs.bash}/bin/bash /home/mia/.config/nixos/scripts/check_for_directory_change.sh";
  #       Environment = "DISPLAY=:0.0";
  #       Path = with pkgs; [ libnotify dbus coreutils bash which ];
  #     };
  #   };
  #
  #   timers.matteo-syncthing = {
  #     Timer = {
  #       OnBootSec = "1m";
  #       OnUnitActiveSec = "1m";
  #       Unit = "matteo-syncthing.service";
  #     };
  #     Install.WantedBy = [ "default.target" ];
  #   };
  # };

  # home.file

  # Let Home Manager install and manage itself.
  programs = {
    home-manager.enable = true;
    eza = {
      enable = true;
      enableFishIntegration = true;
      icons = "auto";
      extraOptions = [
        "-g"
        "--short-nix"
        "--header"
        "--hyperlink=auto"
      ];
    };
  };
}
