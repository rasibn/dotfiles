---
name: nixos-setup
description: How to install software, add app configs, or add global Claude Code skills on this NixOS machine. Use whenever the user asks to install/remove a package or program, enable a service, add a dotfile/config, or add/install a Claude skill globally. Everything is declarative via the flake in ~/assets/dotfiles/nix-hm — never use imperative installs (nix-env, nix profile install, apt, npm -g, pip --user, curl | sh).
---

# Installing things on this NixOS machine

Everything lives in the dotfiles repo `~/assets/dotfiles` (`$DOTFILE_DIR`); the flake is
`nix-hm/`. Read `nix-hm/AGENTS.md` before non-trivial changes.

Workflow: **edit config → `git add` new files (the flake only sees tracked files; don't
stage unrelated changes) → ask the user to run `nswitchu`.**

**Never build.** No `nixos-rebuild`, `nix build`, foreground or background. The user
builds and applies with `nswitchu` (needs their sudo password).

## Where things go

| What | File |
|---|---|
| GUI / desktop apps, dev tools | `nix-hm/modules/desktop_application.nix` |
| CLI tools, TUI apps, terminals | `nix-hm/modules/terminal.nix` (`cliTools`, `devTools`, `tuiApps`, `emulatorsApps`) |
| Languages / toolchains / LSPs | `nix-hm/modules/languages.nix` |
| Fonts, desktop utilities | `nix-hm/modules/desktop.nix` |
| User services | `nix-hm/modules/services.nix` |
| Fish aliases/functions | `nix-hm/modules/terminal_fish.nix` |
| Editable dotfile symlinks | `nix-hm/modules/environment.nix` |
| Claude Code skills | `shared/claude/skills/<name>/` (auto-linked, see below) |
| System-level (root services, hardware) | `nix-hm/configuration.nix` |
| Host-only packages | `nix-hm/hosts/{desktop,laptop}/default.nix` |
| Non-nixpkgs software | `nix-hm/flake.nix` inputs |

Unfree is allowed; channel is nixos-unstable.

## App config files

Config sources live in `shared/` (cross-platform) or `desktop/linux/`, linked live in
`environment.nix`:

```nix
".config/foo".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/shared/foo";
```

Edits to linked files apply without a switch; only adding/removing a link needs
`nswitchu`. Don't use `builtins.readFile` / inline `extraConfig` instead.

## Global Claude Code skills

Put them in `shared/claude/skills/<name>/`. `nix-hm/modules/claude.nix` links each folder
to `~/.claude/skills/<name>` — no Nix edit needed, just `git add` and `nswitchu` once.
Later edits need no switch.
