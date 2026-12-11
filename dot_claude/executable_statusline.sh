#!/bin/bash
# Claude Code status line:
#   model · mode · dir  branch · ctx %
# Uses the terminal's ANSI colors (follows Ghostty's Catppuccin light/dark).
# Plan usage is tracked outside Claude Code (AgentBar on macOS, Omarchy's widget on Linux).

input=$(cat)

IFS=$'\x1f' read -r model effort fast style dir ctx < <(
  jq -r '[
    .model.display_name, .effort.level, .fast_mode, .output_style.name,
    .workspace.current_dir, .context_window.used_percentage
  ] | map(. // "" | tostring) | join("\u001f")' <<<"$input"
)

dim=$'\033[2m' reset=$'\033[0m'
sep=" ${dim}·${reset} "

# Green < 50%, yellow < 80%, red otherwise
pct() {
  local p
  p=$(printf '%.0f' "$1")
  local color=$'\033[32m'
  ((p >= 50)) && color=$'\033[33m'
  ((p >= 80)) && color=$'\033[31m'
  printf '%s%s%%%s' "$color" "$p" "$reset"
}

out="$model"

mode="$effort"
[[ "$fast" == true ]] && mode="${mode:+$mode }⚡fast"
[[ -n "$style" && "$style" != default ]] && mode="${mode:+$mode }($style)"
[[ -n "$mode" ]] && out+="${sep}${mode}"

if [[ -n "$dir" ]]; then
  out+="${sep}\033[34m${dir##*/}${reset}"
  branch=$(git -C "$dir" --no-optional-locks branch --show-current 2>/dev/null)
  [[ -n "$branch" ]] && out+=" \033[35m ${branch}${reset}"
fi

[[ -n "$ctx" ]] && out+="${sep}ctx $(pct "$ctx")"

printf '%b\n' "$out"
