{
  config,
  pkgs,
  ...
}: {
  # Laptop-specific configuration

  home.packages = with pkgs; [
    android-tools
  ];

  programs.waybar.settings.mainBar = {
    position = "bottom";
    margin-top = 0;
    margin-bottom = 7;
  };
}
