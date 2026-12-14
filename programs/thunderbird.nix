{...}: {
  programs.thunderbird = {
    enable = true;
    profiles."an977kcn.default" = {
      isDefault = true;
      settings = {
        "ui.activecaption.dark" = "#1F1F1F";
        "ui.captiontext.dark" = "#F5F5F6";
        "ui.-moz-field.dark" = "#292929";
        "ui.-moz-fieldtext.dark" = "#F5F5F6";
      };
    };
  };

  # Keep Thunderbird's existing profile name and directory mapping.
  home.file.".thunderbird/profiles.ini".enable = false;
}
