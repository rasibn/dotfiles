# Claude Code: global skills.
#
# Each folder in shared/claude/skills/ is linked to ~/.claude/skills/<folder>.
# To add a skill: create the folder, `git add` it, then run nswitchu.
{
  config,
  lib,
  ...
}: let
  dotfiles_dir = "${config.home.homeDirectory}/assets/dotfiles";

  # Every directory inside shared/claude/skills (git-tracked only).
  skillFolders = builtins.readDir ../../shared/claude/skills;
  skillNames = lib.attrNames (lib.filterAttrs (name: type: type == "directory") skillFolders);

  linkSkill = name: {
    name = ".claude/skills/${name}";
    value.source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/shared/claude/skills/${name}";
  };
in {
  home.file = lib.listToAttrs (map linkSkill skillNames);
}
