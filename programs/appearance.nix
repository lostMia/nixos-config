{
  config,
  lib,
  pkgs,
  ...
}: let
  primaryColor = "#9966FF";
  backgroundColor = "#171717";
  graphite = pkgs.graphite-gtk-theme.override {
    themeVariants = ["purple"];
    colorVariants = ["dark"];
    tweaks = ["darker" "normal"];
  };
in {
  _module.args = {inherit primaryColor backgroundColor;};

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
    gtk4.extraCss = ''
      /* Override Graphite's .osd rule for SwayOSD. */
      window#osd {
        border-radius: 999px;
        border: 2px solid ${primaryColor};
        background: ${backgroundColor};
      }

      window#osd progressbar {
        min-width: 132px;
      }
    '';
    iconTheme = {
      name = "Tela-purple-dark";
      package = pkgs.tela-icon-theme.overrideAttrs (_: {
        postPatch = ''
          substituteInPlace install.sh --replace-fail '#7e57c2' '${primaryColor}'
        '';
      });
    };
  };

  xdg.configFile."swayosd/config.toml".text = ''
    [server]
    show_percentage = true
  '';

  xdg.configFile."systemd/user/polkit-mate.service.d/theme.conf".text = ''
    [Service]
    Environment=GTK_THEME=MatePolkit
  '';

  xdg.dataFile."themes/MatePolkit/gtk-3.0/gtk.css".text = ''
    @import url("file://${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}/gtk-3.0/gtk.css");
    @define-color accent ${primaryColor};

    dialog.background { background: ${backgroundColor}; color: #edebf2; }
    dialog > box { margin: 10px; }
    box.horizontal > box.vertical > label:nth-child(2), expander { color: #bdbbc4; }
    box.vertical > box.vertical > label, expander label link:link, expander label link:visited {
      color: mix(@accent, white, 0.45);
    }
    expander { margin: 6px; }

    entry, button { background: #29292c; border-radius: 10px; }
    buttonbox button.default { background: @accent; color: #101014; }
    buttonbox button.default:hover { background: shade(@accent, 1.15); }
    buttonbox button:first-child:hover { background: #e78284; color: #101014; }
  '';

  dconf.settings."org/gnome/desktop/interface".accent-color = "purple";

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 64;
  };
}
