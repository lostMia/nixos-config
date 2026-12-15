{pkgs, ...}: {
  services = {
    gnome.gnome-keyring.enable = true;
  };

  systemd.user.services.polkit-mate = {
    description = "MATE Polkit authentication agent";
    wantedBy = ["graphical-session.target"];
    after = ["graphical-session.target"];
    partOf = ["graphical-session.target"];
    serviceConfig = {
      ExecStart = "${pkgs.mate-polkit}/libexec/polkit-mate-authentication-agent-1";
      Restart = "on-failure";
    };
  };

  security = {
    polkit.enable = true;
    pam.services = {
      keepass.fprintAuth = true;
      keepassxc.fprintAuth = true;
      login = {
        enableGnomeKeyring = true;
        fprintAuth = true;
      };
      swaylock.enableGnomeKeyring = true;
      sudo.fprintAuth = true;
      polkit-1.fprintAuth = true;
    };
  };
}
