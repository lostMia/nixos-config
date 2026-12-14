{
  config,
  lib,
  pkgs,
  ...
}: let
  primaryColor = "#9966FF";
  graphite = pkgs.graphite-gtk-theme.override {
    themeVariants = ["purple"];
    colorVariants = ["dark"];
    tweaks = ["darker" "normal"];
  };
in {
  _module.args.primaryColor = primaryColor;

  home.packages = with pkgs; [
    glib
    gtk3
    gtk4
    nwg-look
    lxappearance

    nerd-fonts.hack
    nerd-fonts.comic-shanns-mono
    comic-mono
    comic-relief
  ];

  programs.dircolors = {
    enable = true;
    enableFishIntegration = true;
    settings = lib.mkForce {}; # The template already contains the full colour database.
    extraConfig = let
      channel = offset: toString (lib.fromHexString (builtins.substring offset 2 primaryColor));
      rgb = lib.concatMapStringsSep ";" channel [1 3 5];
    in
      builtins.replaceStrings ["@primaryRGB@"] [rgb] (builtins.readFile ../resources/.dircolors);
  };

  fonts.fontconfig.enable = true;

  gtk = {
    enable = true;
    colorScheme = "dark";
    theme = {
      name = "Graphite-purple-Dark";
      package = graphite.overrideAttrs (old: {
        postPatch =
          old.postPatch
          + ''
            substituteInPlace src/sass/_colors.scss --replace-fail '$purple-300' '${primaryColor}'
          '';
      });
    };
    gtk4.theme = config.gtk.theme;
    iconTheme = {
      name = "Tela-purple-dark";
      package = pkgs.tela-icon-theme.overrideAttrs (_: {
        postPatch = ''
          substituteInPlace install.sh --replace-fail '#7e57c2' '${primaryColor}'
        '';
      });
    };
  };

  dconf.settings."org/gnome/desktop/interface".accent-color = "purple";

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 64;
  };
}
