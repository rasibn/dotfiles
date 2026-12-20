{
  config,
  pkgs,
  ...
}: let
  mainTools = with pkgs; [
    waybar
    rofi-unwrapped
    pavucontrol
    brightnessctl
    wf-recorder
    slurp
    swappy # A Wayland native snapshot and editor tool (hyprland binds)
    satty # screenshot annotation (niri, desktop/linux/niri/screenshot.sh)
    hyprlock
    swayidle
    swaybg
    xwayland-satellite
    grim
    libnotify
    # swaylock-effects
    # waypaper # TODO: waypaper and hyprpaper both are probably not needed
  ];

  fonts = with pkgs; [
    nerd-fonts.caskaydia-cove
    font-awesome
    inter
  ];

  backgroundUtils = with pkgs; [
    gnome-keyring
    udiskie #  to manage removable media from userspace
  ];
in {
  # programs = { };

  fonts.fontconfig = {
    enable = true;
    defaultFonts = {
      sansSerif = ["Inter" "Liberation Sans"];
      serif = ["Inter" "Liberation Serif"];
      monospace = ["CaskaydiaCove Nerd Font" "Liberation Mono"];
    };
  };

  home.packages =
    mainTools
    ++ fonts
    ++ backgroundUtils;
}
