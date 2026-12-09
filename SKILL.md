---
name: high-quality-screenshots-for-authors
description: Load this skill before checking, taking or sending any screenshot, figure or image for a book, publisher (such as Packt), course or article. Its pcheck command measures format, dpi, pixel size and missing -fullscreen partners, which you can't judge by looking at an image. macOS.
---

# Screenshots for authors

In the commands below, replace `SKILL_DIR` with this skill's base directory (the path shown when the skill loaded).

## Rules (Packt's; most publishers are similar)

- PNG or TIFF. Never JPG.
- 300 dpi AND at least 2000 px on the shortest edge. Only pixels count: the dpi tag adds none.
- A small region `NAME-snip.png` needs a full-screen partner `NAME-fullscreen.png`.
- File names: `B<bookcode>_<chapter>_<figure>`, for example `B12345_04_01`.
- Show only what the text discusses. No empty space. No personal data.

## Commands

| Command | What it does |
|---|---|
| `pshot [NAME]` | Interactive capture: 3-second countdown, then the user drags a region, presses Space and clicks a window (whole window), or presses Esc (cancel). Saves a 300 dpi PNG. Under 2000 px it saves `NAME-snip.png` and `NAME-fullscreen.png`. Copies the snip (or the single file) to the clipboard. Never overwrites. |
| `pgrab NAME` | Moves the newest PNG from `~/Downloads` (last 10 minutes) to the folder as `NAME.png`, sets 300 dpi, checks it, copies it to the clipboard (not `-fullscreen` files). |
| `pcheck FILE...` | Read-only check of format, dpi and size. Exit code 1 if any file fails. |

Folder: `~/Documents/Packt-screenshots` (or `$PSHOT_DIR`). Auto names: `${PSHOT_PREFIX:-figure}_01`, `_02`, ... `PSHOT_CLIPBOARD=0` turns off the clipboard copy.

## Steps

1. **Never run `pshot` yourself.** It waits for the user's mouse. Tell the user to type this in the Claude Code prompt, with the real path:
   `! source SKILL_DIR/scripts/pshot.zsh && pshot`
   Add the name if the user gave one: `... && pshot B12345_04_01`. The `source` part is required because the `!` shell does not read `~/.zshrc`. Use the same prefix for `pgrab`. In the Terminal app, `pshot` alone works once installed.
2. **"command not found" in the Terminal app** means it isn't installed. Run `zsh SKILL_DIR/scripts/install.sh` yourself, then tell the user to open a new Terminal window.
3. **Pick the method** from what the user is capturing:
   - Desktop app or terminal window: `pshot`.
   - Web page, Jupyter notebook or GitHub: the Chrome steps below, then `pgrab`.
   - Chart made in code: don't screenshot it. Save it with `dpi=300` at a size whose shortest side is at least 6.67 inches, plus an SVG copy.
   - Plain terminal text: suggest a code block in the chapter instead of an image.
4. **Check the files yourself** (read-only, safe to run). If the user names no files, check the whole folder:
   `zsh -c 'source SKILL_DIR/scripts/pshot.zsh && pcheck ~/Documents/Packt-screenshots/*'`
   Trust `pcheck`, not your eyes, for format, dpi, size and missing `-fullscreen` partners. Every file must end with `✓ meets Packt's rules`. Report each `✗` line and its fix. Never call a JPG acceptable. If the folder is empty, say so and ask where the files are.
5. **To review what's in a shot**, open the image file directly with your file-reading tool. Don't make copies.
   Flag text cut off at the edges, browser tabs, the address bar, emails, people's names, keys and tokens.

## Chrome steps (web pages)

1. Press Cmd+Option+I, then Cmd+Shift+M.
2. Set the size to 1000 x 700. Click ⋮, then Add device pixel ratio, and set DPR to 3.
3. Press Cmd+Shift+P, type `screenshot`, then choose:
   - Capture screenshot, then `pgrab NAME`.
   - Capture area screenshot, then `pgrab NAME-snip`. Then Capture screenshot of the same view, then `pgrab NAME-fullscreen`.

## Tell the user before capturing

- Turn on Do Not Disturb in Control Center.
- Hide the Dock: Option+Cmd+D.
- Close other tabs and windows.
- Keep emails, names, keys, tokens and home-folder paths out of the shot.
- Use the same theme and font size across a chapter.
