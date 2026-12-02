{
  pkgs,
  inputs,
  system,
  ...
}: let
  voxtype = inputs.voxtype.packages.${system}.vulkan;
in {
  home.packages = with pkgs; [
    voxtype
    wtype
    wl-clipboard
    pkgs.thunar
    pkgs.thunar-volman # for removable drives
    pkgs.tumbler # for thumbnails
    mpv
    feh

    # Development tools
    claude-code
    t3code
    vscode
    # jetbrains.idea-community # or jetbrains.idea-ultimate
    brave

    # godot

    # stremio
    # qbittorrent-enhanced
    transmission_4-gtk

    # inputs.zen-browser.packages."${system}".default
  ];
}
