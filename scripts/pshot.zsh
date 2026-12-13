# High-quality screenshot helpers for authors, macOS (zsh). Sourced from ~/.zshrc by install.sh.
# Commands: pshot, pgrab, pcheck. See SKILL.md / README.md.

# >>> pshot: screenshots for Packt (PNG, 300 dpi, shortest edge >= 2000 px) >>>
#   pshot           wait 3 s (switch to your window), drag a region, save it in ~/Documents/Packt-screenshots
#   pshot NAME      the same, with your own name, e.g. pshot B12345_04_01
#   pcheck FILE...  check images you already have against Packt's rules
# No NAME: the next free ${PSHOT_PREFIX:-figure}_NN (set e.g. export PSHOT_PREFIX=B12345_04 per chapter).
# If the region is under 2000 px on its shortest edge, it is saved as NAME-snip.png together with
# NAME-fullscreen.png of the laptop screen, as Packt asks. Other folder: export PSHOT_DIR=...
# The snip (or the single file) is copied to the clipboard; PSHOT_CLIPBOARD=0 turns that off.
# Wait time: PSHOT_DELAY (default 3). Capture on the laptop screen: the 1080p monitor can't reach 2000 px.
_pshot_report() {
  local f=$1 w h dpi kb ext=${1:e:l}
  [[ -f $f ]] || { echo "✗ $f: no such file"; return 1; }
  w=$(sips -g pixelWidth "$f" 2>/dev/null | awk '/pixelWidth/{print $2}')
  h=$(sips -g pixelHeight "$f" 2>/dev/null | awk '/pixelHeight/{print $2}')
  dpi=$(sips -g dpiWidth "$f" 2>/dev/null | awk '/dpiWidth/{printf "%d", $2}')
  kb=$(( $(stat -f %z "$f") / 1024 ))
  if [[ -z $w || -z $h ]]; then echo "✗ $f: not an image sips can read"; return 1; fi
  local short=$(( w < h ? w : h )) ok=0
  echo "$f: ${w} x ${h} px, ${dpi} dpi, ${kb} KB"
  [[ $ext == (png|tif|tiff) ]] || { echo "  ✗ format .$ext: Packt wants PNG or TIFF, never JPG. Capture it again as PNG: converting keeps the JPG blur"; ok=1; }
  (( dpi >= 300 )) || { echo "  ✗ ${dpi} dpi: needs 300 (sips -s dpiWidth 300 -s dpiHeight 300 \"$f\")"; ok=1; }
  if (( short < 2000 )) && [[ $2 == snip || ${f:t:r} == *-snip ]]; then
    echo "  ✓ snip (${short} px is fine: Packt crops it from the -fullscreen file)"
  elif (( short < 2000 )); then echo "  ✗ too small: shortest edge ${short} px, Packt needs 2000"; ok=1
  fi
  # pcheck passes no $2: a -snip there must already have its -fullscreen partner beside it.
  if [[ -z $2 && ${f:t:r} == *-snip ]]; then
    local -a partner=( ${f%-snip.*}-fullscreen.(png|tif|tiff)(N) )
    (( ${#partner} )) || { echo "  ✗ no partner: also needs ${${f:t:r}%-snip}-fullscreen.png"; ok=1; }
  fi
  (( ok == 0 )) && echo "  ✓ meets Packt's rules"
  return $ok
}

_pshot_short() {
  local w h
  w=$(sips -g pixelWidth "$1" | awk '/pixelWidth/{print $2}'); h=$(sips -g pixelHeight "$1" | awk '/pixelHeight/{print $2}')
  echo $(( w < h ? w : h ))
}

_pshot_copy() {
  # Copy an image to the clipboard, ready to paste. Turn off with: export PSHOT_CLIPBOARD=0
  [[ ${PSHOT_CLIPBOARD:-1} == 0 ]] && return
  [[ -f $1 ]] || { echo "✗ $1: no such file (ls ${1:h} to see the names)"; return 1; }
  osascript -e 'on run argv' -e 'set the clipboard to (read (POSIX file (item 1 of argv)) as «class PNGf»)' -e 'end run' "$1" >/dev/null 2>&1 \
    && echo "📋 Copied ${1:t} to the clipboard" || echo "  (couldn't copy ${1:t} to the clipboard)"
}

pshot() {
  [[ $1 == -* ]] && { echo "usage: pshot [NAME]    e.g. pshot  or  pshot B12345_04_01"; return 2; }
  local dir=${PSHOT_DIR:-$HOME/Documents/Packt-screenshots} name=${1%.png} n=1
  mkdir -p "$dir" || return 1
  if [[ -z $name ]]; then
    local p=${PSHOT_PREFIX:-figure}
    while [[ -e $dir/${p}_${(l:2::0:)n}.png || -e $dir/${p}_${(l:2::0:)n}-snip.png ]]; do (( n++ )); done
    name=${p}_${(l:2::0:)n}
  fi
  local one="$dir/$name.png" snip="$dir/$name-snip.png" whole="$dir/$name-fullscreen.png" f
  for f in "$one" "$snip" "$whole"; do [[ -e $f ]] && { echo "$f already exists: pick another name or delete it"; return 1; }; done
  local delay=${PSHOT_DELAY:-3}
  if (( delay > 0 )); then
    echo -n "Switch to the window you want. Selecting in"
    for (( n = delay; n > 0; n-- )); do echo -n " $n"; sleep 1; done; echo
  fi
  screencapture -i -o -x -t png "$snip"
  [[ -f $snip ]] || { echo "Cancelled: nothing saved"; return 1; }
  if (( $(_pshot_short "$snip") >= 2000 )); then
    mv "$snip" "$one"
    sips -s dpiWidth 300 -s dpiHeight 300 "$one" >/dev/null
    _pshot_report "$one"; _pshot_copy "$one"; return
  fi
  screencapture -x -m -t png "$whole"
  sips -s dpiWidth 300 -s dpiHeight 300 "$snip" "$whole" >/dev/null
  echo "The region is under 2000 px, so the laptop's full screen was saved too (Packt needs both):"
  _pshot_report "$snip" snip
  _pshot_report "$whole" || echo "  The full screen is too small: is the laptop your main display? (System Settings > Displays)"
  _pshot_copy "$snip"
}

pcheck() {
  (( $# )) || { echo "usage: pcheck FILE..."; return 2; }
  local f bad=0
  for f in "$@"; do _pshot_report "$f" || bad=1; done
  return $bad
}
# <<< pshot <<<

# >>> pgrab: file a browser screenshot for Packt >>>
#   pgrab NAME    takes the newest PNG in ~/Downloads (from the last 10 minutes), renames it to
#                 NAME.png in ~/Documents/Packt-screenshots (or $PSHOT_DIR), sets 300 dpi and checks it.
#   For a snip and its partner: pgrab B12345_02_03-snip, then pgrab B12345_02_03-fullscreen
pgrab() {
  if [[ -z $1 || $1 == -* ]]; then echo "usage: pgrab NAME    e.g. pgrab B12345_02_01"; return 2; fi
  local src=${PSHOT_DOWNLOADS:-$HOME/Downloads} dir=${PSHOT_DIR:-$HOME/Documents/Packt-screenshots} name=${1%.png}
  local newest=( "$src"/*.png(N.om[1]mm-10) )
  (( ${#newest} )) || { echo "No PNG saved in $src in the last 10 minutes"; return 1; }
  local out="$dir/$name.png"
  [[ -e $out ]] && { echo "$out already exists: pick another name or delete it"; return 1; }
  mkdir -p "$dir" && mv "$newest[1]" "$out" || return 1
  echo "Took ${newest[1]:t}"
  sips -s dpiWidth 300 -s dpiHeight 300 "$out" >/dev/null
  if [[ $name == *-snip ]]; then _pshot_report "$out" snip; else _pshot_report "$out"; fi
  [[ $name == *-fullscreen ]] || _pshot_copy "$out"   # keep the snip on the clipboard, not its partner
}
# <<< pgrab <<<
