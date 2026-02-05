#!/usr/bin/env bash
# Claude Code statusline script
# Reads JSON from stdin and outputs a formatted status line

command -v jq >/dev/null 2>&1 || exit 0

input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name // empty')
cdir=$(echo "$input" | jq -r '.workspace.current_dir // empty')
pdir=$(echo "$input" | jq -r '.workspace.project_dir // empty')
ctx=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
style=$(echo "$input" | jq -r '.output_style.name // empty')

ddir=$(echo "$cdir" | sed "s|^$HOME|~|")

git_info=""
if [ -n "$pdir" ] && [ -d "$pdir/.git" ]; then
  cd "$pdir" 2>/dev/null
  branch=$(git --no-optional-locks rev-parse --abbrev-ref HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    git --no-optional-locks diff-index --quiet HEAD -- 2>/dev/null || gstat="*"
    git_info=" $(printf '\033[35m')⎇ $branch$gstat$(printf '\033[0m')"
  fi
fi

out="$(printf '\033[36m')$(whoami)@$(hostname -s)$(printf '\033[0m')"
[ -n "$ddir" ] && out="$out $(printf '\033[33m')📁 $ddir$(printf '\033[0m')"
out="$out$git_info"
[ -n "$model" ] && out="$out $(printf '\033[34m')🤖 $model$(printf '\033[0m')"
[ -n "$style" ] && [ "$style" != "null" ] && out="$out $(printf '\033[36m')✨ $style$(printf '\033[0m')"

if [ -n "$ctx" ] && [ "$ctx" != "null" ]; then
  ci=$(printf "%.0f" "$ctx")
  if [ "$ci" -ge 90 ]; then
    cc='\033[31m'
  elif [ "$ci" -ge 70 ]; then
    cc='\033[33m'
  else
    cc='\033[32m'
  fi
  out="$out $(printf "$cc")📊 ${ci}%$(printf '\033[0m')"
fi

echo "$out"
