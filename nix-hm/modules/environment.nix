{
  config,
  pkgs,
  ...
}: let
  dotfiles_dir = "${config.home.homeDirectory}/assets/dotfiles";
  assets_dir = "${config.home.homeDirectory}/assets";
  works_dir = "${config.home.homeDirectory}/work";
  projects_dir = "${config.home.homeDirectory}/projects";
in {
  home.sessionVariables = {
    EDITOR = "nvim";
    PROJECT_DIR = projects_dir;
    WORK_DIR = works_dir;
    ASSET_DIR = assets_dir;
    DOTFILE_DIR = dotfiles_dir;
  };

  home.sessionPath = ["${config.home.homeDirectory}/.laravel/bin"];

  home.file = {
    ".config/rofi".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/rofi";
    ".config/mako/config".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/mako/config";
    ".config/nvim".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/shared/nvim";
    ".config/herdr".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/shared/herdr";
    ".config/fish/functions/cwt.fish".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/shared/fish/functions/cwt.fish";
    ".config/fish/functions/git-wt.fish".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/shared/fish/functions/git-wt.fish";
    ".config/fish/functions/przed.fish".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/shared/fish/functions/przed.fish";
    ".config/fish/functions/prnvim.fish".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/shared/fish/functions/prnvim.fish";
    ".wezterm.lua".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/.wezterm.lua";
    ".config/ghostty".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/ghostty";
    ".config/waybar".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/waybar";

    ".config/niri".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/niri";
    ".config/hypr/hyprlock.conf".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/hypr/hyprlock.conf";
    # Hyprland configuration retained for switching back from Niri.
    # ".config/hypr/hyprland.lua".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/hypr/hyprland.lua";
    # ".config/hypr/.luarc.json".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/hypr/.luarc.json";
    # ".config/hypr/hyprpaper.conf".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/hypr/hyprpaper.conf";
    # ".config/hypr/monitors.conf".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/hypr/monitors.conf";
    # ".config/hypr/workspaces.conf".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/hypr/workspaces.conf";
    # ".config/hypr/hyprlock.png".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/hypr/hyprlock.png";
    # ".config/hypr/hypridle.conf".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/hypr/hypridle.conf";
    # ".config/hypr/thunder.png".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/hypr/thunder.png";
    # ".config/hypr/wallpaper.png".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/desktop/linux/hypr/wallpaper.png";
  };
}
