{pkgs, ...}: {
  environment.systemPackages = [pkgs.swayfx];

  # Configure keymap in X11
  services.xserver = {
    enable = false;
    xkb = {
      layout = "de";
      variant = "bone";
    };
  };

  xdg.portal = {
    config.common.default = "*";
    enable = true;
    wlr.enable = true;
    extraPortals = [pkgs.xdg-desktop-portal-gtk];
  };
}
