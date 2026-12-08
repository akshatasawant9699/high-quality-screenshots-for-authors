---
name: high-quality-screenshots-for-authors
description: Take, file and check print-quality screenshots on macOS for a book, course or article, following publisher image guidelines (Packt's by default) (PNG or TIFF, 300 dpi, at least 2000 px on the shortest edge, a -snip plus -fullscreen pair for small regions). Use when the user wants to take book or author screenshots, capture a region or window for a publisher such as Packt, check images against print or Packt rules, file a browser/DevTools screenshot, or export charts for print.
---

# High-quality screenshots for authors

Helpers in `scripts/pshot.zsh`, loaded from `~/.zshrc`:

| Command | What it does |
|---|---|
| `pshot [NAME]` | 3-second countdown, the user drags a region (Space = whole window, Esc = cancel). Saves to `~/Documents/Packt-screenshots` (or `$PSHOT_DIR`) as PNG at 300 dpi with no window shadow. If the region is under 2000 px on its shortest edge, it saves `NAME-snip.png` plus `NAME-fullscreen.png` of the main display. No NAME: the next free `${PSHOT_PREFIX:-figure}_NN`. Never overwrites. |
| `pgrab NAME` | Moves the newest PNG in `~/Downloads` (last 10 minutes) to the folder as `NAME.png`, sets 300 dpi and checks it. For Chrome DevTools captures. |
| `pcheck FILE...` | Read-only check of existing images: format, dpi, shortest edge. Exit 1 if any fails. |

## Packt's rules (from the Packt Author Image Guidelines)

- PNG or TIFF, **never JPG**. Keep originals; share the whole folder with the editor.
- 300 dpi and **2000 px minimum on the shortest edge**. The dpi tag adds no detail: only pixels count.
- Show only what the text discusses: focused windows, no empty space, windows not so large that text becomes unreadable.
- For every small snip, also supply the full screen: `NAME-snip.png` and `NAME-fullscreen.png`.
- File names: `B<bookcode>_<chapter>_<figure>`, e.g. `B12345_04_01`. The editor supplies the book code.

## Workflow

1. **Installed?** Run `zsh -ic 'whence -w pshot pgrab pcheck'`. If any is missing, run
   `scripts/install.sh` from this skill's folder (idempotent; adds one `source` line to `~/.zshrc`
   and prints each display's resolution against the 2000 px rule).
2. **Interactive capture is the user's.** `pshot` waits for a mouse selection, so ask the user to run it
   themselves (in Claude Code: `! pshot` or `! pshot B12345_04_01`). Don't run it from a tool call.
   The first run triggers macOS Screen Recording permission for the terminal.
3. **Which method:**
   - Desktop apps and the terminal: `pshot`, on a screen whose resolution passes (a Retina laptop does;
     a 1920 x 1080 monitor never does).
   - Web pages, Jupyter notebooks, GitHub: the Chrome DevTools method (below), then `pgrab NAME`.
     It gives 3x pixels without tiny text, works on any screen, and never shows the address bar
     (where tokens can appear).
   - Charts made in code: don't screenshot them. Export at 300 dpi with a size whose shortest side is at
     least 6.67 in (2000 / 300), e.g. matplotlib `fig.savefig("x.png", dpi=300)`, plus an SVG or PDF copy.
   - Text-only terminal output: suggest a code block in the chapter instead of an image.
4. **Check before sending:** `pcheck ~/Documents/Packt-screenshots/*.png`. Every file should say
   "✓ meets Packt's rules" (a `-snip` may be small when its `-fullscreen` partner passes).

## Chrome DevTools method (browser content)

1. Open the page, press Cmd+Option+I, then Cmd+Shift+M (device toolbar).
2. Set the size to 1000 x 700. Click ⋮ › Add device pixel ratio, set DPR to 3 (gives 3000 x 2100 px).
3. Cmd+Shift+P, type `screenshot`:
   - Capture screenshot (visible area), then `pgrab B12345_04_01`
   - Capture area screenshot (one cell or table), then `pgrab B12345_04_02-snip`, and a Capture
     screenshot of the same view, then `pgrab B12345_04_02-fullscreen`
   - Capture node screenshot (an element selected in the Elements panel) works the same way.

## Before capturing

- Do Not Disturb on; close unrelated tabs and windows; hide bookmarks and side panels.
- No personal data in the shot: home-folder paths with a user name, emails, API keys, tokens.
- Consistent theme and font size across a chapter. In JupyterLab: Settings › Theme › Light, and
  Increase Code/Content Font Size so screenshot text is close to the book's text size.
