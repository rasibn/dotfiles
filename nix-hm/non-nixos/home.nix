{
  config,
  pkgs,
  inputs,
  system,
  username,
  homeDirectory,
  stateVersion,
  ...
}: {
  imports = [./modules];

  home = {
    inherit username homeDirectory stateVersion;
    packages = with pkgs; [
      inputs.herdr.packages.${system}.herdr
      android-tools
      scrcpy
      beamPackages.elixir
      beamPackages.erlang
      beamPackages.elixir-ls
    ];
  };

  programs.home-manager.enable = true;
}
