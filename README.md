# Mac Dotfiles

Repository containing dotfiles appropriate for use on Mac laptops.

# Quick Start

Both laptops use the same branch and files; machine differences are selected
automatically. You no longer need a separate `natera` branch after the unified
configuration has been merged into `main`.

Before you begin, you should review all of the
steps in this quick start, so that you understand
what will happen when you run these scripts.
Otherwise, you may lose your dotfiles!

## Step 1: Pre-Bootstrap

Step 1: Run pre bootstrap script:

```
./pre_bootstrap.sh
```

This script does the following:

* Creates an SSH key
* Installs scripts to the `~/scripts` directory
* Creates the `~/.vim` directory structure and installs the
  solarized color scheme (no vim plugins; see below)
* Changes Mac settings and defaults
* Installs and configures python (we use [pyenv](https://github.com/pyenv/pyenv)
  to install and manage multiple versions of Python
  side-by-side)
* Installs Homebrew (the Mac package manager)
* Installs useful packages using Homebrew
* Installs herdr from its release binaries (`herdr_install.sh`)
* Sets bash as the default shell (happens after
  the Homebrew version of bash has been installed)

It is recommended you review the settings that will
be changed on your Mac (`mac_settings.sh`) and the
software that will be installed (`brew_install.sh`)
before you run any scripts.

## Step 2: Bootstrap

Update the checkout explicitly before installing (`git pull --ff-only` on the
shared branch). Bootstrap does **not** pull or switch branches for you.

The bootstrap script will do a diff between your
dotfiles and the new dotfiles, so you can see
all the changes that you will lose (in red) and
all of the new content (in green).

If there are many changes, do the diff manually by
running the script:

    ./diff_dotfiles.sh

Otherwise, run the bootstrap script, review the 
changes, and type "y" or "yes":

    ./bootstrap.sh

Again, the bootstrap script will ask you for your
confirmation before overwriting your files,
but **you _will_ lose unsaved changes in your
existing dotfiles**!

After installing, open a new terminal or run `exec bash -l` to load the new
configuration. Bootstrap does not source the profile inside its installer shell.

## Machine Profiles

`.config/dotfiles/machine.sh` is the single source of machine detection. It uses
the `hostname` command and strips domain suffixes such as `.local`:

| Hostname | Profile / prompt name | Settings |
| --- | --- | --- |
| `creid-mac` (also `natty`) | `natty` | Natera AWS/Okta, Netskope certificates, Bedrock tools, Synapse, work and personal Git identities, unsigned commits |
| `kraken` | `kraken` | Personal AI tools and API keys, Android/Spicetify, personal Git identities, unsigned commits |
| Anything else | `generic` / actual hostname | Common shell settings; no corporate or personal AI setup or default Git identity |

Common settings stay in `.bash_profile`, `.aliases`, `.exports`, `.gitconfig`,
and the other top-level dotfiles. Each laptop's differences live under
`.config/dotfiles/machines/<profile>/`:

* `profile.sh`: environment variables, tool paths, optional local secret files.
* `aliases.sh`: machine-specific aliases and functions (loaded after common aliases).
* `home/`: files copied into `~` after the shared dotfiles, for files whose
  contents differ per laptop. `home/.gitconfig_machine` holds the Git identity,
  signing, and per-directory identity overrides; the `.gitconfig_ch4zm`,
  `.gitconfig_eeggwall`, and (natty only) `.gitconfig_charlesreid1` identities
  name that laptop's SSH key.

Homebrew prefers `/opt/homebrew` on natty and `/usr/local` on kraken, falling back
to the installed prefix if necessary. Both use `main`'s newer tmux shortcuts.
Shared Ghostty, cmux, and uv configuration is retained. cmux reads
`~/.config/cmux/cmux.json` only from 0.64.0 on; bootstrap warns when the installed
app is older.

Git cannot test a hostname in its config, so bootstrap copies the selected
profile's `home/` into `~`; the shared `~/.gitconfig` includes the
`~/.gitconfig_machine` it installs. Shell startup does not change Git
configuration. Re-run bootstrap after renaming a laptop or changing its Git
profile. A file must not exist both at the top level and in a `home/` overlay:
the overlay is copied second and would silently win. Bootstrap never deletes, so
a file dropped from an overlay stays in `~` until removed by hand.

API keys remain in local files (`~/.synapse_api_key` on natty;
`~/.gemini_api_key` and `~/.deepseek_api_key` on kraken). Missing keys, Rust setup,
or pyenv no longer cause startup errors. Keep other private settings in
`~/.extra`, which is still loaded last among the shell dotfiles.

For testing or a renamed laptop, explicitly override detection:

```bash
DOTFILES_MACHINE=natty ./diff_dotfiles.sh
DOTFILES_MACHINE=kraken ./diff_dotfiles.sh
# Use the same override for bootstrap and future shell startup if needed.
```

Do not switch profiles inside an already configured shell: aliases and exported
variables from the previous profile may remain. Use a fresh shell/environment.

Run the isolated tests (they install only into temporary homes, not your home):

```bash
python3 -B tests/test_machine_profiles.py
```

# Claude Code (dot-claude)

Claude Code's configuration lives in its own private repo, dot-claude
(`git@git.charlesreid1.com:ai/dot-claude.git`,
[web](https://git.charlesreid1.com/ai/dot-claude)), checked out as `~/.claude`.
Its `~/.claude/Readme.md` explains that repo, its `bin/claude-config` helper,
and how to bootstrap a machine. The two repos split one job: this repo decides
which context a machine uses and how `claude` starts; dot-claude holds what
Claude Code loads.

This repo's part:

* `.config/dotfiles/machines/<profile>/aliases.sh` has the `claude` launchers.
  Each passes `--settings "$(_claude_settings)"`, the path of a file that
  `_claude_settings` writes under `~/.claude/cache/launch-settings/`. The file
  holds the machine's dot-claude context (natty's launchers use
  `contexts/natera`, kraken's `claude` alias uses `contexts/kraken`), the
  project's own `autoMemoryDirectory`, and the spinner verbs from
  `~/.claude/bin/claude-config verbs`. Claude Code layers the file over the
  shared settings. A session started another way (`command claude`, an IDE)
  skips the context's settings and shows the built-in spinner verbs.
* `.config/dotfiles/machines/<profile>/profile.sh` exports what Claude Code
  needs at startup: natty's `AWS_PROFILE` for Bedrock, and any variable that a
  dot-claude MCP manifest references as `${VAR}`.

On a new machine, run this repo's bootstrap first, then dot-claude's: clone it
to `~/.claude` and run `~/.claude/bin/claude-config bootstrap <context>`. A new
machine profile here needs a matching `contexts/<context>/` in dot-claude.

# How Does This Repo Work?

This repository contains dotfiles in the top
level of the repository. These dotfiles are
installed using the `bootstrap.sh` script.
That's the main purpose of the repository.

Config files that live under `~/.config/` (e.g.
`~/.config/ghostty/config`) are kept at the same
path under `.config/` in this repository. The
bootstrap script's rsync creates the directories
in your home directory if they don't exist yet.

But because there are a lot of supplementary
things to do when customizing a new or existing
Mac, we have the `pre_boostrap.sh` script to
perform those tasks.

We recommend you open the scripts and read them
to see what they do.

# Notes on Large Changes

Big refactors of individual dotfiles get a standalone write-up so the git
history is not a pile of unexplained magic:

* [VIMRC_REFACTOR.md](VIMRC_REFACTOR.md): September 2026 rewrite of `.vimrc`
  with Claude Code. Bugs fixed, dead weight removed, behaviour changes,
  and the new plugin-free `,bb` Black shortcut.

# herdr

[HERDR.md](HERDR.md) is the crash course: herdr (an agent-aware terminal
multiplexer) with tmux's keys from `.config/herdr/config.toml`, the
`scripts/hc` wrapper for one-agent-per-item swarms, and the workflows built on
the dot-claude repo's `session-plugins/`.
