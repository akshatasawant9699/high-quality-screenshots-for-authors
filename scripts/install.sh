#!/bin/zsh
# Install the Packt screenshot helpers (pshot, pgrab, pcheck) for the current user.
# Safe to run again: it only adds one `source` line to ~/.zshrc, once.
set -e
here=${0:A:h}
script="$here/pshot.zsh"
line="source \"$script\"   # Screenshot helpers for authors: pshot, pgrab, pcheck"
folder="$HOME/Documents/Packt-screenshots"

[[ $(uname) == Darwin ]] || { echo "These helpers need macOS (screencapture and sips)."; exit 1; }
zsh -n "$script"

touch ~/.zshrc
if grep -Fq "$script" ~/.zshrc; then
  echo "✓ ~/.zshrc already loads $script"
elif grep -q '^pshot()' ~/.zshrc; then
  echo "✗ ~/.zshrc already defines its own pshot(). Remove that block first (from '# >>> pshot' to '# <<< pgrab <<<'), then run this again."
  exit 1
else
  printf '\n%s\n' "$line" >> ~/.zshrc
  echo "✓ Added to ~/.zshrc: $line"
fi

mkdir -p "$folder"
echo "✓ Screenshots will be saved in $folder (change it with: export PSHOT_DIR=...)"

echo
echo "Your displays (Packt needs 2000 px on the shortest edge):"
system_profiler SPDisplaysDataType 2>/dev/null | awk -F': ' '/Resolution:/{
  split($2, a, " x "); w=a[1]+0; h=a[2]+0; s=(w<h?w:h)
  printf "  %s  %s\n", $2, (s>=2000 ? "✓ full-screen shots pass" : "✗ too small: capture on another screen, or use the Chrome method in README.md")
}'
echo
echo "Next: open a new terminal (or run: source ~/.zshrc), then run: pshot"
echo "The first capture asks for Screen Recording permission for your terminal. Allow it and run pshot again."
