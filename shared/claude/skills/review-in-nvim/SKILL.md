---
name: review-in-nvim
description: Open code for the user to read or review in Neovim inside a new herdr tab — Diffview for changes (uncommitted work, a commit, a branch or PR range), a quickfix list for whole files or specific locations. This is the user's preferred way to read code. Use whenever the user asks to see, open, show, review or look at files, changes, a diff, a commit or "what you changed", and after finishing a code change when they want to review it — instead of pasting code or diffs into chat.
---

# Review in Neovim (herdr)

Open code in a new focused herdr tab with nvim via
`~/.claude/skills/review-in-nvim/scripts/review-open`:

- **Changes → `diff`** (Diffview). Args go straight to `:DiffviewOpen`.
- **Whole files / locations → `files`** (quickfix list). Entries are
  `path[:line[:col]][:note]`; the note is the quickfix text — use it to say why the spot matters.

```bash
review-open diff                          # uncommitted changes
review-open diff HEAD~1..HEAD -- src/api  # a commit, limited to paths
review-open diff main...HEAD              # branch vs main
review-open files src/new.ts "src/auth.ts:42: token refresh"
```

Options before the args: `--cwd DIR` (default `$PWD`), `--label TEXT` (tab name),
`--print` (print the nvim command instead of opening — use if herdr fails).

- Untracked files don't show in `diff`; `git add -N` them first or use `files`.
- Don't close the tab; the user does. Don't also paste the code into chat.
