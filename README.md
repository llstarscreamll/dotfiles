# Dotfiles (macOS + Omarchy)

Minimal [chezmoi](https://www.chezmoi.io/) setup for a new Mac: Homebrew packages, Ghostty (Catppuccin light/dark), mise, and a few OS defaults. On [Omarchy](https://omarchy.org/) (Arch Linux) it only brings the Claude Code setup, a few apps and Omarchy overrides (see [Omarchy (Linux)](#omarchy-linux)).

## Bootstrap (fresh Mac)

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/llstarscreamll/dotfiles/master/bootstrap.sh)"
```

That installs Homebrew (if needed), clones this repo to `~/.dotfiles`, installs chezmoi, and runs `chezmoi init --apply`. The first run asks for your name, personal email and work email (stored in `~/.config/chezmoi/chezmoi.toml` from [`.chezmoi.toml.tmpl`](.chezmoi.toml.tmpl), used by the git config). It ends by generating an SSH key (see below).

Already cloned locally? `./bootstrap.sh` from the repo root works the same.

## Day-1 packages

| Package | Via |
|---------|-----|
| mise | brew |
| Ghostty | brew cask |
| JetBrainsMono Nerd Font | brew cask |
| tmux | brew |
| Rex (terminal multiplexer, persistent sessions) | brew cask (`rex-app`, macOS 15+) |
| Tailscale | brew cask (`tailscale-app`); log in from the menu bar app |
| Grok Build desktop (Cursor) | brew cask (`grok-build-app`); installs `Grok Build.app` and the `cursor` command |
| Grok Build CLI | brew cask (`grok-build`); installs `grok` and `agent` |

Ghostty uses **Catppuccin Mocha** (dark) / **Latte** (light) and follows the system appearance. tmux ([`dot_config/tmux/tmux.conf`](dot_config/tmux/tmux.conf)) uses only the terminal's ANSI colours, so it follows whatever theme Ghostty shows. btop ([`dot_config/btop/btop.conf`](dot_config/btop/btop.conf)) does the same via its built-in `TTY` theme; `save_config_on_exit = false` stops btop from overwriting the chezmoi-managed file, so change settings there, not in btop's menu.

Also applies: faster key repeat, disables Ctrl+Arrow Mission Control shortcuts, clears the Dock, Touch ID for `sudo` (`/etc/pam.d/sudo_local`, works inside tmux via `pam-reattach`).

Scrolling: natural on the trackpad, classic on mice. macOS has one switch for both, so [LinearMouse](https://linearmouse.org/) reverses mouse scrolling ([`dot_config/linearmouse/linearmouse.json`](dot_config/linearmouse/linearmouse.json)). Grant it Accessibility access and enable "Start at login" once.

## Add more tools later

1. Edit [`Brewfile`](Brewfile) (e.g. `cask "figma"`, `brew "neovim"`).
2. Run `chezmoi apply` (re-runs brew bundle; also updates `~/Brewfile`).

Apps not on homebrew-cask live under [`homebrew/Casks/`](homebrew/Casks/) (e.g. [AgentBar](https://agentbar.greatpixels.com/)) and install on the same `chezmoi apply`.

Agent skills (Claude Code, Cursor, opencode): add a `<repo> <skill>` line to [`Skillfile`](Skillfile) and run `chezmoi apply`.

AWS skills and the AWS MCP server come from `aws configure agent-toolkit --yes` (run once by `chezmoi apply`). Update them with `aws agent-toolkit update-skill --all`; find more with `aws agent-toolkit search-skills --search-query <query> --region us-east-1`.

Own skills live in [`dot_agents/skills/`](dot_agents/skills/) (`~/.agents/skills/`, read by Cursor and opencode). Claude Code needs a matching symlink in [`dot_claude/skills/`](dot_claude/skills/): a `symlink_<skill>` file containing `../../.agents/skills/<skill>`.

Global agent instructions live in [`dot_config/agents/AGENTS.md`](dot_config/agents/AGENTS.md) (`~/.config/agents/AGENTS.md`), shared by Claude Code (imported from `dot_claude/CLAUDE.md`), opencode (symlinked from `dot_config/opencode/`) and Grok Build (`grok` / `agent`).

herdr integrations (Claude Code, opencode) are installed by `herdr integration install`, not tracked: herdr rewrites its hook files on update. The hook entry in [`dot_claude/settings.json.tmpl`](dot_claude/settings.json.tmpl) uses the exact command herdr writes, so reinstalling doesn't duplicate it.

Scripts share snippets from [`.chezmoitemplates/`](.chezmoitemplates/) (e.g. `{{ template "brew-env" . }}`).

Managed configs live as chezmoi source files (`dot_zshrc`, `dot_config/...`). Add new ones with:

```bash
chezmoi add ~/.config/herdr/config.toml
```

## Omarchy (Linux)

Omarchy already configures shell, terminal, editor, git and dev tools, so on Linux [`.chezmoiignore`](.chezmoiignore) skips everything except:

| What | Source | Notes |
|------|--------|-------|
| Claude Code | [`run_onchange_before_10-omarchy-packages.sh`](.chezmoiscripts/run_onchange_before_10-omarchy-packages.sh.tmpl) | `omarchy-install-ai-cli claude`: package `claude-code` from Omarchy's repo (updated by `omarchy update`), herdr hooks, `~/.claude/CLAUDE.md` → `~/.agents/AGENTS.md` link |
| Claude settings, status line, output style | [`dot_claude/`](dot_claude/) | Same as macOS; `CLAUDE.md` is skipped (Omarchy owns the link) |
| Global agent instructions | [`dot_config/agents/AGENTS.md`](dot_config/agents/AGENTS.md) | `~/.agents/AGENTS.md` (Omarchy's shared file) is a symlink to it ([`dot_agents/symlink_AGENTS.md.tmpl`](dot_agents/symlink_AGENTS.md.tmpl)) |
| Agent skills | [`Skillfile`](Skillfile), [`dot_agents/skills/`](dot_agents/skills/) | Installed for Claude Code only, via `npx` (`npm` is added) |
| Slack Desktop | same packages script | `omarchy-pkg-add slack-desktop` from Omarchy's repo (updated by `omarchy update`) |
| JetBrains Toolbox, AWS VPN Client | same packages script | AUR (`jetbrains-toolbox`, `awsvpnclient`); enables `awsvpnclient.service` |
| OpenSSH server | same packages script | `sudo systemctl enable --now sshd.service`; needed for Rex clients (and any SSH access) from other machines. Port 22 must be open in the firewall if one is active |
| Rex server (no app on Linux) | same packages script | Official `install.sh` adds the Rex pacman repo (`/etc/pacman.d/rex.conf`) and installs `rex` without `-Syu` on Omarchy; `omarchy update` keeps it current. `rex server install` runs a personal server (user unit, runs while logged out). Connect from Rex for Mac with **Add Remote Host…** → `ssh://<user>@<host>`. `omarchy refresh pacman` / `omarchy channel set` drop the repo: run `curl -fsSL https://pkgs.superlogical.com/rex/install.sh \| sh` again (`chezmoi apply` only re-runs the script when it changes) |
| hunk | same packages script | `mise use -g hunk@latest` (adds it to the unversioned `~/.config/mise/config.toml`); no theme config on Linux |
| git-flow ([git-flow-next](https://github.com/gittower/git-flow-next)) | same packages script | `mise use -g github:gittower/git-flow-next@latest`, same as on the Mac |
| Neovim (LazyVim) extras | [`dot_config/nvim/lua/plugins/extras.lua`](dot_config/nvim/lua/plugins/extras.lua) | Only this file; the rest of `~/.config/nvim` is Omarchy's (theme, hot reload, `autoformat = false` kept). Adds extras `lang.markdown` (render-markdown, markdown-preview, marksman, markdownlint-cli2), `lang.json`, `formatting.prettier` and `spelllang = en,es`; disables LazyVim's import-order check (extras load after `plugins`). Skipped on macOS, where `lazy.lua` imports them |
| Keybindings | [`dot_config/hypr/bindings.lua`](dot_config/hypr/bindings.lua) | Copilot key toggles dictation; Omarchy's push-to-talk on Right Alt/AltGr (`ALT + Alt_R`, `ISO_Level3_Shift`) is unbound so AltGr types backticks. Alt+Space still toggles dictation |
| Keyboard + scrolling | [`dot_config/hypr/input.lua`](dot_config/hypr/input.lua) | Omarchy's template with natural scroll on the touchpad; layouts left at Omarchy's default |
| Git config | [`dot_config/git/`](dot_config/git/) | Same as macOS: name/emails from chezmoi data, work email under `~/Code/Ubits/` (`gitdir/i`, so `~/code` on case-insensitive macOS matches too), global ignore. On Linux it includes Omarchy's defaults (`/usr/share/omarchy/config/git/config`: aliases `co`/`br`/`ci`/`st`, diff/branch/tag settings) first, so they stay current with `omarchy update` and your settings win on overlap |
| Shell aliases | [`dot_bashrc`](dot_bashrc) | Omarchy's `~/.bashrc` template plus `c` (clear, replaces Omarchy's `c` = opencode), `q` (exit), `l`/`ll` (eza long listing with git status; `ll` adds hidden files); sources the unversioned `~/.bashrc.local` (machine-specific config, e.g. written by staff-harness) |
| SSH agent, config and key | [`run_once_after_99-ssh-key.sh`](.chezmoiscripts/run_once_after_99-ssh-key.sh.tmpl), [`dot_config/uwsm/env.d/20-ssh-agent`](dot_config/uwsm/env.d/20-ssh-agent), [`private_dot_ssh/private_config`](private_dot_ssh/private_config) | Enables `ssh-agent.socket` (user unit), sets `SSH_AUTH_SOCK` for the session (next login), generates the key if missing; see [SSH key](#ssh-key-github--bitbucket) |

Not on Linux: AWS agent toolkit (skills + MCP server), Cursor/opencode skills, zsh config.

Omarchy overrides follow the [Omarchy dotfiles manual](https://omarchy.org/manual/dotfiles/): personal files in `~/.config/hypr/*.lua` override Omarchy's defaults in `/usr/share/omarchy` (never edit those). If an Omarchy update resets `input.lua`, it keeps the old one as `.bak.<timestamp>`; run `chezmoi apply` again.

Bootstrap (git is preinstalled; the script installs chezmoi with `omarchy-pkg-add`):

```bash
git clone https://github.com/llstarscreamll/dotfiles.git ~/.dotfiles && ~/.dotfiles/bootstrap.sh
```

It asks for sudo (packages, AUR builds, the VPN service) and for name/emails (used by the git config). Then run `claude` to log in.

## Useful commands

```bash
chezmoi diff
chezmoi apply
chezmoi cd          # open source dir
chezmoi source-path
```

## SSH key (GitHub / Bitbucket)

Generated by the last bootstrap step ([`run_once_after_99-ssh-key.sh`](.chezmoiscripts/run_once_after_99-ssh-key.sh.tmpl), skipped if `~/.ssh/id_ed25519` exists): asks for a passphrase and copies the public key to the clipboard.

| | macOS | Omarchy |
|---|---|---|
| Agent | Built in | `ssh-agent.socket` (OpenSSH user unit), enabled by the script |
| `SSH_AUTH_SOCK` | Set by macOS | [`dot_config/uwsm/env.d/20-ssh-agent`](dot_config/uwsm/env.d/20-ssh-agent), from the next login |
| Passphrase | Stored in the Keychain (`UseKeychain`) | Kept by the agent until logout (`AddKeysToAgent`) |
| Clipboard | `pbcopy` | `wl-copy` |

[`private_dot_ssh/private_config`](private_dot_ssh/private_config) is shared: `IgnoreUnknown UseKeychain` keeps the macOS-only option from breaking OpenSSH on Linux, and `bitbucket.org` is routed to `ssh.bitbucket.org` (Bitbucket moved SSH there), so `git@bitbucket.org:…` URLs keep working.

Paste it in [GitHub → SSH keys](https://github.com/settings/ssh/new) or [Bitbucket → SSH keys](https://bitbucket.org/account/settings/ssh-keys/), then verify:

```bash
ssh -T git@github.com
ssh -T git@bitbucket.org
```
