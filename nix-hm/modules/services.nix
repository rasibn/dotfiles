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

  # Hold Right Alt to dictate (keyd turns it into F13 in configuration.nix).
  systemd.user.services.hex-ptt = {
    Unit = {
      Description = "Hex hold-to-dictate on Right Alt";
      After = ["graphical-session.target"];
      PartOf = ["graphical-session.target"];
    };
    Service = {
      ExecStart = pkgs.writers.writePython3 "hex-ptt" {
        libraries = [pkgs.python3Packages.evdev];
        flakeIgnore = ["E501"];
      } (builtins.readFile ../pkgs/hex-ptt.py);
      Environment = ["PATH=${config.programs.hex.package}/bin"];
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = ["graphical-session.target"];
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
