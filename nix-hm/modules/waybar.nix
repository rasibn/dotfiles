{
  config,
  lib,
  ...
}: let
  dotfiles_dir = "${config.home.homeDirectory}/assets/dotfiles";
  waybar_dir = "${dotfiles_dir}/desktop/linux/waybar";
in {
  programs.waybar = {
    enable = true;
    settings.mainBar = {
      layer = "top";
      position = lib.mkDefault "top";
      height = 32;
      margin-top = lib.mkDefault 7;
      margin-bottom = lib.mkDefault 0;
      margin-left = 0;
      margin-right = 0;
      spacing = 2;
      width = 1180;

      modules-left = ["niri/workspaces" "custom/open-windows"];
      modules-center = ["clock"];
      modules-right = [
        "tray"
        "privacy"
        "cpu"
        "memory"
        "network"
        "pulseaudio"
        "battery"
        "custom/recording"
        "custom/power"
      ];

      "niri/workspaces" = {
        all-outputs = true;
        # Named workspaces 1-4 always show; niri's extra empty workspace gets no label.
        format = "{icon}";
        format-icons = {
          "1" = "1";
          "2" = "2";
          "3" = "3";
          "4" = "4";
          default = "";
        };
      };

      "niri/window" = {
        format = "{app_id}";
        max-length = 36;
        rewrite = {
          "^com\\.mitchellh\\.ghostty$" = "Ghostty";
          "^brave-browser$" = "Brave";
          "^firefox$" = "Firefox";
        };
        separate-outputs = true;
      };

      "custom/open-windows" = {
        exec = "${waybar_dir}/scripts/open-windows.sh --watch";
        return-type = "json";
        format = "{text}";
        restart-interval = 1;
        escape = false;
        tooltip = false;
        hide-empty-text = true;
      };

      network = {
        format-wifi = "󰤨 {essid}";
        format-ethernet = "󰈀 Wired";
        format-disconnected = "󰤭 Disconnected";
        interval = 5;
      };

      pulseaudio = {
        on-click = "pavucontrol";
        format = "{icon} {volume}%";
        format-muted = "󰖁 muted";
        format-icons = ["󰕿" "󰖀" "󰕾"];
      };

      battery = {
        interval = 30;
        states = {
          warning = 25;
          critical = 12;
        };
        format = "{icon} {capacity}%";
        format-charging = "󰂄 {capacity}%";
        format-plugged = "󰚥 {capacity}%";
        format-icons = ["󰁺" "󰁼" "󰁾" "󰂀" "󰁹"];
        tooltip-format = "{timeTo}";
      };

      # Only visible while the mic or a screen share is in use.
      privacy = {
        icon-spacing = 4;
        icon-size = 13;
        transition-duration = 250;
        modules = [
          {
            type = "screenshare";
            tooltip = true;
          }
          {
            type = "audio-in";
            tooltip = true;
          }
        ];
      };

      # CPU and RAM stay hidden until they pass 70%.
      cpu = {
        interval = 3;
        format = "";
        format-warning = "󰍛 {usage}%";
        states.warning = 70;
        on-click = "ghostty -e htop";
      };

      memory = {
        interval = 5;
        format = "";
        format-warning = "󰘚 {percentage}%";
        states.warning = 70;
        tooltip-format = "{used:0.1f} / {total:0.1f} GiB used";
        on-click = "ghostty -e htop";
      };

      "custom/recording" = {
        exec = "pgrep -x wf-recorder >/dev/null && echo '● REC'";
        interval = 1;
        format = "{}";
        hide-empty-text = true;
        tooltip = true;
        tooltip-format = "Screen recording in progress";
      };

      "custom/power" = {
        exec = "echo '⏻'";
        interval = "once";
        on-click = "rofi -show p -modi p:${dotfiles_dir}/desktop/linux/rofi/powermenu";
        tooltip = true;
        tooltip-format = "Power options";
      };

      clock = {
        format = "{:%a %d %b · %H:%M}";
        on-click = "notify-send -a Calendar -t 2000 '󰃭  Opening Google Calendar' 'calendar.google.com in Brave' && xdg-open https://calendar.google.com";
        tooltip = true;
        tooltip-format = "<tt><small>{calendar}</small></tt>\n\nClick to open Google Calendar";
        calendar = {
          mode = "month";
          format.today = "<span color='#b82d68'><b><u>{}</u></b></span>";
        };
      };
    };
  };

  xdg.configFile."waybar/style.css".source = config.lib.file.mkOutOfStoreSymlink "${waybar_dir}/style-niri.css";
}
