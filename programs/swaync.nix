{
  primaryColor,
  backgroundColor,
  ...
}: let
  topOffset = 31;
  rowPadding = 5;
in {
  xdg.configFile."swaync/icons".source = ../resources/notifications;

  services.swaync = {
    enable = true;

    settings = {
      widgets = ["title" "dnd" "notifications"];
      positionX = "center";
      notification-window-width = 490;
      timeout = 5;
      timeout-low = 5;
      notification-2fa-action = false;
      notification-grouping = false;

      fit-to-screen = false;
      control-center-width = 550;
      control-center-height = 620;
      control-center-margin-top = topOffset;
      control-center-margin-bottom = 10;
    };

    style = ''
      :root {
        --accent: ${primaryColor};
        --cc-bg: ${backgroundColor};
        --text-color: #fafafa;
        --noti-bg: 34, 34, 34;
        --noti-bg-alpha: 1;
        --noti-bg-hover: #484848;
        --noti-bg-focus: transparent;
        --noti-border-color: var(--accent);
        --noti-close-bg-hover: var(--accent);
        --border-radius: 8px;
        --border: 2px solid var(--noti-border-color);
        --notification-shadow: none;
        --notification-icon-size: 32px;
        --font-size-summary: 20px;
        --font-size-body: 18px;
      }

      .control-center, .floating-notifications {
        font-family: "Hack Nerd Font", monospace;
      }

      .control-center {
        border: 2px solid var(--accent);
        border-radius: 12px;
        padding: 4px;
      }

      .widget-title { margin: 10px 12px 0; padding: 4px; }
      .widget-title > label { color: #cba6f7; font-size: 22px; font-weight: bold; }
      .widget-title > button {
        background: transparent;
        color: #cba6f7;
        border: 1px solid var(--accent);
        padding: 4px 12px;
        font-size: 16px;
      }
      .widget-title > button:hover { background: var(--accent); color: black; }

      .widget-dnd { margin: 0 12px 6px; padding: 8px 4px; }
      .widget-dnd label { font-size: 18px; }
      .widget-dnd switch { background: #45424e; border-radius: 20px; }
      .widget-dnd switch:checked { background: var(--accent); }
      .widget-dnd switch slider { background: #fafafa; border-radius: 100%; }

      .widget-notifications { margin: 0; padding: 0; }
      .notification-row .notification-background { padding: ${toString rowPadding}px 10px; }
      .floating-notifications > scrolledwindow { margin-top: ${toString (topOffset - rowPadding)}px; }
      .notification-row .notification-background .notification.low { border-color: #aaff80; }
      .notification-row .notification-background .notification.critical { border-color: #ff8095; }
      .notification-row .notification-background .notification .notification-default-action {
        padding: 8px;
        border-radius: 6px;
      }
      .control-center .notification-content { min-height: 52px; }
      .notification-content .text-box { margin-left: 4px; }
      .notification-content .text-box .body { margin-top: 2px; }
      .notification-row .notification-background .notification .notification-default-action .notification-content .text-box .time {
        color: #b4befe;
        font-size: 14px;
        font-weight: normal;
      }
      .notification-group:focus .notification-background .notification {
        background: #303030;
        box-shadow: inset 4px 0 #b0b0b0;
      }
      .notification-group .notification-row:hover .notification-background .notification {
        background: var(--noti-bg-hover);
      }
      .notification-group .notification-row .notification-background .notification .notification-default-action:hover {
        background: transparent;
      }
    '';
  };
}
