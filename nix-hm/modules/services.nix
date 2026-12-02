{
  config,
  pkgs,
  ...
}: {
  # home-manager services
  services = {
    cliphist = {
      enable = true;
      allowImages = true;
      extraOptions = ["-max-dedupe-search" "10" "-max-items" "500"];
    };
  };

  services.mako = {
    enable = true;
  };

  services.swayosd.enable = true;

  services.swayidle = {
    enable = true;
    timeouts = [{
      timeout = 300;
      command = "${pkgs.hyprlock}/bin/hyprlock";
    }];
    events = {
      before-sleep = "${pkgs.hyprlock}/bin/hyprlock";
      lock = "${pkgs.hyprlock}/bin/hyprlock";
    };
  };
}
