{
  config,
  pkgs,
  ...
}: let
  cliTools = with pkgs; [
    man-pages
    unzip
    lsof
    ncdu
    fzf
    ripgrep
    just
    fd
    bat
    jq
    tokei
    railway
    jujutsu # git alternative
  ];

  devTools = with pkgs; [
    inotify-tools # for golang templ's hotreload
    devenv
    sqlite
    duckdb
    gnumake
    docker-compose
    tree-sitter
    gh-dash
    difftastic
  ];

  emulatorsApps = with pkgs; [
    ghostty
    # wezterm
  ];

  tuiApps = with pkgs; [
    htop-vim
    slumber
    neovim
    zoxide
    # opencode
    codex
    codex-acp
    # lf # file manager in golang
  ];
in {
  programs = {
    # direnv with the fish hook, so `.envrc` (e.g. `use flake`) loads on cd.
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    lazygit.enable = true;
    lazydocker.enable = true;
    gh.enable = true;
    yazi = {
      enable = true;
      shellWrapperName = "y";
      settings = {
        mgr = {
          layout = "auto";
        };
        preview = {
          max_width = 0;
        };
      };
    };
    # television = {
    #   enable = true;
    #   enableFishIntegration = true;
    # };
    # zellij = {
    #   enable = true;
    #   settings = {
    #     keybinds = "tmux";
    #   };
    # };
  };

  # Terminal packages
  home.packages =
    cliTools
    ++ devTools
    ++ tuiApps
    ++ emulatorsApps;
}
