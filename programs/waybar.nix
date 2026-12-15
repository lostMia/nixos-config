{
  lib,
  primaryColor,
  ...
}: let
  lavender = "#b4befe";
  mauve = "#cba6f7";
  cyan = "#89dceb";
  red = "#e78284";
  peach = "#fab387";
  foreground = "#edebf2";

  statusColors = {
    pulseaudio = "#f5c2e7";
    custom-gpu = "#eba0ac";
    memory = red;
    cpu = peach;
    temperature = "#f9e2af";
    battery = "#a6e3a1";
    custom-power-usage = cyan;
    disk = lavender;
  };
  drawerColors = {
    custom-options = "@accent";
    user = lavender;
    idle_inhibitor = cyan;
    custom-quit = "#a6e3a1";
    custom-lock = "#f9e2af";
    custom-reboot = peach;
    custom-power = red;
  };
  # Custom modules receive hover on the box around their label.
  hover = name:
    if lib.hasPrefix "custom-" name
    then "box:hover > #${name}"
    else "#${name}:hover";
  buttonStyle = name: color: let
    status = builtins.hasAttr name statusColors;
    idleStyle =
      if status
      then "text-shadow: 0 0 ${color}"
      else "color: ${color}";
  in ''
    #${name} { ${idleStyle}; }
    ${hover name}${lib.optionalString status ", #${name}.critical"} {
      background-color: ${color};
      border-color: ${color};
      color: #101014;
      ${lib.optionalString status "text-shadow: 0 0 #101014;"}
    }
  '';
  workspaceColors = [
    lavender
    cyan
    "#a6e3a1"
    "#f9e2af"
    peach
    red
    "#eba0ac"
    "#f5c2e7"
    mauve
    "#ffffff"
  ];
  workspaceStyle = number: color: ''
    #workspaces button.workspace-index-${toString number}.focused,
    #workspaces button.workspace-index-${toString number}:hover {
      background: ${color};
    }
  '';
  # A fixed Pango foreground ignores :hover. Paint the nearly transparent
  # glyph with a zero-offset CSS shadow so the value can stay white at rest.
  icon = module: glyph: let
    wide = builtins.elem module ["pulseaudio" "custom-power-usage" "cpu" "memory"];
    spacing = lib.optionalString wide " letter_spacing='10240'";
  in "<span alpha='1'${spacing}>${glyph}</span>";
in {
  programs.waybar = {
    enable = true;
    systemd.enable = true;
    settings = {
      mainbar = {
        layer = "top";
        position = "top";
        # output = "eDP-1";

        modules-left = [
          "group/options"
          "sway/workspaces"
          "custom/notification"
          "group/title"
        ];
        modules-center = [
          "clock"
        ];
        modules-right = [
          "tray"
          "pulseaudio"
          "group/hardware"
          "group/power"
          "disk"
        ];

        "custom/notification" = {
          exec = ''
            swaync-client --subscribe-waybar | jq --unbuffered -c '
              .alt |= sub("inhibited-"; "") |
              .text |= if tonumber > 1 then . else "" end
            '
          '';
          exec-on-event = false;
          return-type = "json";
          format = "<span letter_spacing='4096'>{icon}</span><span size='65%' rise='5800' weight='bold'>{text}</span>";
          format-icons = {
            none = "󰂜";
            notification = "󰂚";
            dnd-none = "󰪑";
            dnd-notification = "󰂛";
          };
          on-click = "swaync-client --toggle-panel";
          on-click-right = "swaync-client --toggle-dnd";
        };

        "group/title" = {
          orientation = "horizontal";
          modules = ["sway/window#wayland" "sway/window#xwayland" "sway/window#name"];
        };
        "group/hardware" = {
          orientation = "horizontal";
          modules = ["custom/gpu" "memory" "cpu" "temperature"];
        };
        "group/power" = {
          orientation = "horizontal";
          modules = ["battery" "custom/power-usage"];
        };

        "custom/options" = {
          format = "   ";
          tooltip = false;
        };

        "idle_inhibitor" = {
          format = "{icon}";
          format-icons = {
            activated = "";
            deactivated = "󰒲";
          };
        };

        "custom/quit" = {
          format = "󰗼";
          tooltip = false;
          on-click = "swaymsg exit";
        };
        "custom/lock" = {
          format = "󰍁";
          tooltip = false;
          on-click = "swaylock";
        };
        "custom/reboot" = {
          format = "";
          tooltip = false;
          on-click = "/run/current-system/sw/bin/reboot";
        };
        "custom/power" = {
          format = "";
          tooltip = false;
          on-click = "/run/current-system/sw/bin/shutdown now";
        };

        "sway/workspaces" = {
          disable-scroll = true;
          format = "{name}";
        };

        # Separate labels let CSS change both protocol colours on title hover.
        "sway/window#wayland" = {
          format = "{shell}";
          rewrite = {
            xdg_shell = "   ";
            xwayland = "";
            "" = "   ᨐ ";
          };
        };
        "sway/window#xwayland" = {
          format = "{shell}";
          rewrite = {
            xdg_shell = "";
            xwayland = "   ";
          };
        };
        "sway/window#name" = {
          format = "{title} ";
          max-length = 25;
          rewrite = {
            "(.*)Mozilla Firefox(.*)" = "󰈹  ";
            "(.*)nvim(.*)" = "  ";
            "(.*)Neovide(.*)" = "  ";
            "(.*)~(.*)" = "  ";
            "(.*)Alacritty(.*)" = "  ";
            "" = "";
          };
        };

        "sway/language" = {
          format = "{variant}";
          tooltip = false;
          on-click = "swaymsg input type:keyboard xkb_switch_layout next";
          rewrite = {
            "(.*)bone(.*)" = "eeeeeeeeeeee ";
            "" = "   ᨐ ";
          };
        };

        "custom/timer" = {
          exec = "/home/mia/.config/nixos/scripts/waybar-timer.sh updateandprint";
          exec-on-event = true;
          return-type = "json";
          interval = 1;
          signal = 4;
          format = "{icon} {0}";
          format-icons = {
            standby = "󰔞";
            running = "󱎫";
            paused = "󱫟";
          };
          on-click = "/home/mia/.config/nixos/scripts/waybar-timer.sh new 25 'notify-send \"Timer done!\"'";
          on-click-middle = "/home/mia/.config/nixos/scripts/waybar-timer.sh cancel";
          on-click-right = "/home/mia/.config/nixos/scripts/waybar-timer.sh togglepause";
          on-scroll-up = "/home/mia/.config/nixos/scripts/waybar-timer.sh increase 60 || /home/mia/.config/nixos/scripts/waybar-timer.sh new 1 'notify-send -u critical \"Timer expired.\"'";
          on-scroll-down = "/home/mia/.config/nixos/scripts/waybar-timer.sh increase -60";
        };

        "clock" = {
          format = " {:%H:%M}";
          format-alt = "{:%A, %B %d, %Y} ";
          tooltip-format = "<tt><small>{calendar}</small></tt>";
          locale = "C";
          calendar = {
            mode = "year";
            mode-mon-col = 3;
            iso8601 = true;
            weeks-pos = "right";
            on-scroll = 1;
            format = {
              months = "<span foreground='${mauve}' weight='bold'>{}</span>";
              weekdays = "<span foreground='${lavender}'>{}</span>";
              weeks = "<span foreground='${cyan}'>{:%V}</span>";
              days = "<span foreground='${foreground}'>{}</span>";
              today = "<span foreground='#000000' background='${primaryColor}' weight='bold'>{}</span>";
            };
          };
          actions = {
            on-click-middle = "shift_reset";
            on-click-right = "mode";
            on-scroll-up = "shift_up";
            on-scroll-down = "shift_down";
          };
        };

        "custom/outside-temperature" = {
          interval = 1;
          exec = "/home/mia/.config/nixos/scripts/get_weather_data.sh";
          tooltip-format = "Innsbruck Temperatur: {}°C";
          format = "T {}°C";
          tooltip = true;
        };

        "tray" = {
          icon-size = 18;
          spacing = 1;
        };

        "pulseaudio" = {
          # Waybar matches PulseAudio states by ascending, inclusive upper bounds.
          states = {
            normal = 120;
            critical = 255;
          };
          format = "${icon "pulseaudio" "{icon}"} {volume}%";
          format-bluetooth = "${icon "pulseaudio" ""} {volume}%";
          format-muted = "󰝟";
          format-icons = {
            headphones = "";
            default = [
              ""
              ""
            ];
          };
          scroll-step = 5;
          on-click = "pamixer -t";
          on-click-right = "pavucontrol";
        };

        "custom/gpu" = {
          interval = 1;
          # Custom modules read the value, tooltip and CSS class on separate lines.
          exec = ''
            awk '{
              print $1
              print $1 "%"
              print ($1 >= 80 ? "critical" : "normal")
              exit
            }' /sys/class/hwmon/hwmon*/device/gpu_busy_percent
          '';
          format = "${icon "custom-gpu" "󰢮"}  {}%";
          tooltip = true;
        };

        "memory" = {
          states.critical = 80;
          interval = 1;
          format = "${icon "memory" ""} {}%";
        };

        "cpu" = {
          states.critical = 80;
          interval = 1;
          format = "${icon "cpu" ""} {usage:2}%";
        };

        "temperature" = {
          interval = 1;
          thermal-zone = 3;
          critical-threshold = 80;
          format = "${icon "temperature" "{icon}"} {temperatureC}°C";
          format-icons = [
            ""
            ""
            ""
            ""
            ""
            ""
            ""
            ""
            ""
            ""
            ""
            ""
          ];
        };

        "battery" = {
          interval = 1;
          states = {
            good = 70;
            warning = 30;
            critical = 15;
          };
          format = "${icon "battery" "{icon}"} {capacity}%";
          format-plugged = "${icon "battery" "󰂄"} {capacity}%";
          format-charging = "${icon "battery" "󰂄"} {capacity}%";
          format-icons = [
            "󰂎"
            "󰁺"
            "󰁻"
            "󰁼"
            "󰁽"
            "󰁾"
            "󰁿"
            "󰂀"
            "󰂁"
            "󰂂"
            "󰁹"
          ];
        };

        "group/options" = {
          orientation = "horizontal";
          drawer = {
            transition-duration = 300;
            children-class = "option";
            transition-left-to-right = true;
          };
          modules = [
            "custom/options"
            "user"
            "idle_inhibitor"
            "group/session"
          ];
        };
        "group/session" = {
          orientation = "horizontal";
          modules = ["custom/quit" "custom/lock" "custom/reboot" "custom/power"];
        };

        "disk" = {
          states.critical = 80;
          interval = 60;
          format = "${icon "disk" "󰋊"} {percentage_used:2}%";
        };

        "custom/power-usage" = let
          script = "/home/mia/.config/nixos/scripts/get_power_usage.sh";
          signal = 8;
        in {
          inherit signal;
          exec = script;
          # Refresh the calling Waybar after the profile switch has finished.
          exec-on-event = false;
          on-click = "${script} cycle && kill -s RTMIN+${toString signal} $PPID";
          interval = 1;
          return-type = "json";
          format = "${icon "custom-power-usage" "{icon}"} {text}";
          format-icons = {
            default = "";
            performance = "";
            balanced = "";
            power-saver = "";
          };
        };

        "user" = {
          format = " {work_d}d {work_H}h";
          interval = 60;
          height = 20;
          width = 20;
        };
      };
    };

    style = ''
      @define-color surface #1e1e21;
      @define-color outline #45424e;
      @define-color accent ${primaryColor};

      * {
        font-size: 22px;
        font-family: "DejaVu Sans Mono", "Hack Nerd Font", monospace;
      }

      window#waybar {
        background: transparent;
        color: ${foreground};
      }

      #workspaces, #title, #clock, #tray, #pulseaudio, #hardware, #power, #disk,
      #custom-options, #user, #idle_inhibitor, #session, #custom-notification {
        background: @surface;
        border: 2px solid @outline;
        border-radius: 20px;
        margin: 0 4px;
        padding: 0 15px;
      }

      /* Let the outer buttons own the end padding so their highlights reach the edge. */
      #workspaces, #hardware, #power, #tray, #session {
        padding: 0;
        border: none;
        box-shadow: inset 0 0 0 2px @outline;
      }

      .module, #tray widget > image, #title {
        transition: background-color 200ms ease, color 200ms ease, border-color 200ms ease, text-shadow 200ms ease;
      }

      #workspaces button {
        min-width: 36px;
        border: none;
        border-radius: 20px;
        box-shadow: none;
        background: transparent;
        color: #dddddd;
        margin: 0;
        padding: 0;
        transition: padding 250ms cubic-bezier(.44, 1.43, .56, 1.37);
      }

      /* Only idle workspaces need extra space at the ends. */
      #workspaces button:first-child { padding-left: 8px; }
      #workspaces button:last-child { padding-right: 8px; }

      #workspaces button.focused, #workspaces button:hover {
        background: @accent;
        color: #000000;
        padding: 0 14px;
      }

      ${lib.concatStringsSep "\n" (lib.imap1 workspaceStyle workspaceColors)}

      #tray widget > image {
        border-radius: 20px;
        padding: 0 2px;
      }
      #tray widget:first-child > image { padding-left: 17px; }
      #tray widget:last-child > image { padding-right: 17px; }
      #tray widget:hover > image { background-color: ${mauve}; }

      #title:hover, #clock:hover { background: ${foreground}; }
      #title:hover #window, #clock:hover { color: #101014; }

      #title { padding: 0 0 0 6px; }
      #window.wayland { color: #ccffcc; }
      .empty #window.wayland { color: inherit; }
      #window.xwayland { color: #ffcccc; }
      #window.name { padding-right: 6px; }
      #clock { padding: 0 20px; }

      #custom-gpu, #memory, #cpu, #temperature,
      #battery, #custom-power-usage, #session .module {
        padding: 2px 12px;
        border-radius: 20px;
      }

      #hardware > :first-child .module, #power > :first-child .module, #session > :first-child .module {
        padding-left: 18px;
      }
      #hardware > :last-child .module, #power > :last-child .module, #session > :last-child .module {
        padding-right: 18px;
      }

      #session .module, #idle_inhibitor, #custom-notification {
        font-family: "Hack Nerd Font Propo";
      }
      #session .module { min-width: 24px; }
      #idle_inhibitor { min-width: 39px; }

      #custom-options, #user, #idle_inhibitor {
        padding: 0 10px;
      }

      /* The slashed bell is 2px wider. The raised count has 1px of trailing space. */
      #custom-notification {
        min-width: 18px;
        padding: 0 10px 0 11px;
      }
      #custom-notification.dnd-none, #custom-notification.dnd-notification,
      #custom-notification.dnd-inhibited-none, #custom-notification.dnd-inhibited-notification {
        min-width: 20px;
        padding: 0 9px 0 10px;
        color: ${red};
        border-color: ${red};
      }
      box:hover > #custom-notification { background-color: #313034; }

      #custom-options {
        border-color: @accent;
        padding-right: 5px;
      }

      /* A transparent icon without trailing text can also hide the next module's icon. */
      #pulseaudio.muted { color: ${statusColors.pulseaudio}; text-shadow: none; }

      ${lib.concatStringsSep "\n" (lib.mapAttrsToList buttonStyle (statusColors // drawerColors))}

      tooltip {
        background: #171717;
        color: ${foreground};
        border: 1px solid @outline;
        border-radius: 12px;
      }

      tooltip label { padding: 5px 9px; }
    '';
  };
}
