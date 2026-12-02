{
  config,
  pkgs,
  inputs,
  ...
}: {
  imports = [inputs.hex.homeManagerModules.hex];

  # Hex: local voice dictation (replaces voxtype). Toggle with Mod+T in niri.
  programs.hex = {
    enable = true;
    # Prebuilt release instead of the flake's from-source build.
    package = pkgs.callPackage ../pkgs/hex-bin.nix {hexSrc = inputs.hex;};
    autostart = true;
  };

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
    timeouts = [
      {
        timeout = 300;
        command = "${pkgs.hyprlock}/bin/hyprlock";
      }
    ];
    events = {
      before-sleep = "${pkgs.hyprlock}/bin/hyprlock";
      lock = "${pkgs.hyprlock}/bin/hyprlock";
    };
  };
}
