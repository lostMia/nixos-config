{
  inputs,
  pkgs,
  unstable,
  very-unstable,
  ...
}: {
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  imports = [
    inputs.codex-desktop.nixosModules.default
  ];

  environment.systemPackages = with pkgs; [
    unstable.neovim
    neovide
    vim
    wget
    firefox-bin
    zoxide
    kitty
    bash
    unstable.signal-desktop
    # electron-bin
    unstable.vesktop
    brightnessctl
    alejandra
    git
    git-credential-manager
    gcc
    unstable.teams-for-linux
    fw-ectool
    killall
    libreoffice
    onlyoffice-desktopeditors
    rustup
    btop
    libnotify
    file
    jq
    unstable.proton-vpn
    unstable.proton-vpn-cli
    fastfetch
    sublime3
    corrupter
    cmatrix
    cbonsai
    asciiquarium-transparent
    obsidian
    auto-cpufreq
    gimp
    unstable.intellij-idea
    awscli2
    very-unstable.codex

    # Python
    (python314.withPackages (ps: [
      ps.requests
      ps.matplotlib
      ps.numpy
      ps.pyperclip
      ps.mysql-connector
      ps.uploadserver
    ]))

    cmake
    gnumake
    fd
    tealdeer
    greetd
    tuigreet
    uwufetch
    fishPlugins.foreign-env
    fortune
    cowsay
    dotacat
    supertuxkart
    # ciscoPacketTracer8
    platformio
    platformio-core
    ffmpeg
    inotify-tools
    stress
    zip
    unzip
    pay-respects
    cups
    google-chrome
    chromium
    chromedriver
    geogebra6
    vlc
    busybox
    nix-ld
    nix-weather
    blender
    direnv
    any-nix-shell
    wev
    sshpass
    jdk25
    nss.tools
    nss
    nspr
    wireshark
    cron
    apacheHttpd
    openssl
    losslesscut-bin
    wireguard-tools
    wireguard-ui
    openocd
    gamemode
    keepassxc
    tcpdump
    iperf
    pinentry-all
    tor-browser
    qbittorrent
    obs-studio
    kdePackages.kdenlive
    unstable.jrnl
    appimage-run
    appimageupdate
    playerctl
    gdb
    remmina
    poppler-utils
    # jetbrains.jdk
    jetbrains.jdk-no-jcef
    antares
    solaar
    unixodbc
    unixodbcDrivers.msodbcsql18
    ripgrep
    unstable.ventoy
    pamixer
    dust
  ];

  environment.unixODBCDrivers = with pkgs.unixodbcDrivers; [
    msodbcsql18
  ];

  programs = {
    fish.enable = true;
    dconf.enable = true;
    gnupg.agent = {
      enable = true;
      pinentryPackage = pkgs.pinentry-all;
      # enableSSHSupport = true;
    };
    nix-ld = {
      enable = true;
    };
    steam.enable = true;
    wireshark.enable = true;
    codexDesktopLinux.enable = true;
  };

  services = {
    gvfs.enable = true;
    udisks2.enable = true;
    devmon.enable = true;
    upower.enable = true;
    power-profiles-daemon.enable = true;
    dbus.enable = true;
    ollama = {
      enable = true;
      package = pkgs.ollama-rocm;
      rocmOverrideGfx = "11.0.2";
    };
  };
}
