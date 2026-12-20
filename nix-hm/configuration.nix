# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  config,
  pkgs,
  stateVersion,
  ...
}: {
  imports = [
    # Hardware configuration is now imported at the flake level
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # networking.hostName is set per host in flake.nix.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Karachi";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ur_PK";
    LC_IDENTIFICATION = "ur_PK";
    LC_MEASUREMENT = "ur_PK";
    LC_MONETARY = "ur_PK";
    LC_NAME = "ur_PK";
    LC_NUMERIC = "ur_PK";
    LC_PAPER = "ur_PK";
    LC_TELEPHONE = "ur_PK";
    LC_TIME = "ur_PK";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.rasib = {
    isNormalUser = true;
    description = "rasib";
    # input: lets the hex-ptt user service read the keyboard (hold-to-dictate).
    extraGroups = ["networkmanager" "wheel" "input"];
    shell = pkgs.fish;
    packages = with pkgs; [];
  };

  # Enable automatic login for the user.
  services.getty.autologinUser = "rasib";

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = ["nix-command" "flakes"];

  # GitHub token for flake fetches (avoids the 60 req/hour unauthenticated API limit).
  # The file lives outside the repo and the Nix store; `!include` ignores it if missing.
  # Contents: access-tokens = github.com=<token>
  nix.extraOptions = ''
    !include /home/rasib/.config/nix/github-token.conf
  '';
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 10d";
  };
  # programs.hyprland.enable = true;
  programs.niri.enable = true;
  programs.fish.enable = true;
  programs.droidcam.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;
  # Right Alt → F13: the hold-to-dictate key for Hex (hex-ptt in services.nix).
  # Apps never see a lone Alt tap, so menus don't steal Hex's paste.
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = ["*"];
      settings.main.rightalt = "f13";
    };
  };
  # udiskie (auto-mount + notifications for USB drives) needs udisks2.
  services.udisks2.enable = true;
  # Home Manager owns swayidle; Hyprlock authenticates through PAM on Niri.
  security.pam.services.hyprlock = {};
  # services.hypridle.enable = true;
  services.gnome.gnome-keyring.enable = true;
  virtualisation.docker.enable = true;

  # Voxtype needs access to input devices for global hotkeys and text insertion.
  services.udev.extraRules = ''
    SUBSYSTEM=="input", KERNEL=="event*", TAG+="uaccess"
    KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess", GROUP="input", MODE="0660", OPTIONS+="static_node=uinput"
  '';

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    #  wget
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Tailscale VPN (free personal plan). Log in once with: sudo tailscale up
  services.tailscale.enable = true;
  # T3 Code server (port 3773) is reachable only over Tailscale, not the LAN.
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [3773];

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = stateVersion; # Centralized stateVersion for all hosts # Did you read the comment?
}
