---
name: nixos-setup
description: How to install software, add app configs, or add global Claude Code skills on this NixOS machine. Use whenever the user asks to install/remove a package or program, enable a service, add a dotfile/config, or add/install a Claude skill globally. Everything is declarative via the flake in ~/assets/dotfiles/nix-hm — never use imperative installs (nix-env, nix profile install, apt, npm -g, pip --user, curl | sh).
---

# Installing things on this NixOS machine

All persistent setup lives in the dotfiles repo `~/assets/dotfiles` (`$DOTFILE_DIR`).
The NixOS + Home Manager flake is `~/assets/dotfiles/nix-hm/`. Read `nix-hm/AGENTS.md`
there before non-trivial changes — it has repo conventions and past lessons.

Workflow is always: **edit config → git add new files → build → user runs `nswitchu`**.

## Where things go

| What | File |
|---|---|
| GUI / desktop apps, dev tools (vscode, brave, claude-code, …) | `nix-hm/modules/desktop_application.nix` → `home.packages` |
| CLI tools, TUI apps, terminals | `nix-hm/modules/terminal.nix` (`cliTools`, `devTools`, `tuiApps`, `emulatorsApps`) |
| Programming languages / toolchains / LSPs | `nix-hm/modules/languages.nix` |
| Fonts, desktop utilities | `nix-hm/modules/desktop.nix` (`mainTools`, `fonts`, `backgroundUtils`) |
| User services (systemd user units) | `nix-hm/modules/services.nix` |
| Fish aliases/functions | `nix-hm/modules/terminal_fish.nix` |
| Editable dotfile symlinks | `nix-hm/modules/environment.nix` → `home.file` with `mkOutOfStoreSymlink` |
| Claude Code skills (auto-linked) | `shared/claude/skills/<name>/` — wired by `nix-hm/modules/claude.nix` |
| System-level (programs.*, services needing root, hardware) | `nix-hm/configuration.nix` |
| Host-only packages | `nix-hm/hosts/{desktop,laptop}/default.nix` |
| New flake (non-nixpkgs) software | `nix-hm/flake.nix` inputs (+ overlay or `inputs.<x>.packages.${system}`) |

Pick the module matching the category; don't dump everything into `home.nix`.
Unfree packages are allowed (`allowUnfree = true`). Channel is nixos-unstable.

### Finding a package name

```sh
nix search nixpkgs <name>          # or check https://search.nixos.org
nix eval nixpkgs#<attr>.meta.description   # confirm the attr exists
```

Prefer a Home Manager `programs.<name>.enable` module when one exists and the user
wants it configured; otherwise just add it to `home.packages`.

## App config files (dotfiles)

Config sources live in the repo under `shared/` (cross-platform) or `desktop/linux/`.
Link them live into `$HOME` in `environment.nix`:

```nix
".config/foo".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles_dir}/shared/foo";
```

Out-of-store symlinks mean later edits to the file apply immediately without a rebuild;
only adding/removing the link needs `nswitchu`. Don't use `builtins.readFile` / inline
`extraConfig` for things that follow this pattern.

## Adding a global Claude Code skill

Skills live in `~/assets/dotfiles/shared/claude/skills/<skill-name>/SKILL.md`.
`nix-hm/modules/claude.nix` auto-links every directory there to `~/.claude/skills/<skill-name>`
(each one individually, so `~/.claude/skills/synced/` is untouched). No Nix edit needed:

1. Create `shared/claude/skills/<skill-name>/SKILL.md` with frontmatter:
   ```markdown
   ---
   name: <skill-name>
   description: <what it does + when to use it; this drives triggering>
   ---
   <instructions>
   ```
   Optional extra files (scripts/, references/) go in the same folder.
2. `git -C ~/assets/dotfiles add shared/claude/skills/<skill-name>` — the flake only sees git-tracked files.
3. Build + switch (below). After that, editing the skill needs no rebuild.

Project-only skills go in `<repo>/.claude/skills/` instead and need no Nix change.

## Build and apply

1. **Track new files**: `git add` any new file the config references (only those — don't
   stage the user's unrelated changes).
2. **Build (no sudo, safe to run yourself)** to catch errors:
   ```sh
   cd ~/assets/dotfiles/nix-hm
   host=$(test -d /sys/class/power_supply/BAT0 -o -d /sys/class/power_supply/BAT1 && echo laptop || echo desktop)
   nixos-rebuild build --flake .#$host
   ```
   (Leaves a `result` symlink; that's fine.)
3. **Activate**: `nswitchu` (fish function: auto-detects laptop/desktop, runs
   `sudo nixos-rebuild switch --flake $DOTFILE_DIR/nix-hm/#<host>`). It needs the user's
   sudo password, so Claude can't run it — ask the user to type `! nswitchu` in the
   prompt (or run it in their terminal) and enter their password.
4. **Verify** after they switch: e.g. `which <pkg>`, `ls -l ~/.claude/skills/`, service status.
   Don't claim something is installed until the switch actually ran.

## Rules

- Never install imperatively (nix-env, `nix profile install`, global npm/pip/cargo installs,
  curl-pipe scripts) as the persistent solution. `nix shell nixpkgs#<pkg>` is fine for a
  one-off temporary use.
- Never hand-edit `/nix/store` or Home Manager–generated links.
- Keep edits minimal and in the existing style (alejandra formatting, comments with `#`).
- Don't commit unless asked.
