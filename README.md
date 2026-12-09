# High-quality screenshots for authors

One command to take print-quality screenshots on a Mac for a book, course or article:
PNG, 300 dpi, at least 2000 px on the shortest edge, and a `-snip` plus `-fullscreen` pair when
you capture a small area.

The checks follow Packt's author image guidelines, which are close to what most publishers ask
for. Working with a different publisher? Compare their rules with the list in
[SKILL.md](SKILL.md) ("Packt's rules").

It's also a [Claude Code](https://claude.com/claude-code) skill: ask Claude "take a screenshot for my book" or
"check my screenshots for the publisher" and it follows `SKILL.md`. The commands work without Claude too.

**Which model?** Sonnet picks the skill up on its own. Haiku follows it well but doesn't load it by
itself. Either add the rule in [Make Claude always use it](#make-claude-always-use-it-optional), or start
your request with `/high-quality-screenshots-for-authors`, for example
`/high-quality-screenshots-for-authors check my screenshots`.

## Install (macOS)

```bash
git clone https://github.com/akshatasawant9699/high-quality-screenshots-for-authors ~/.claude/skills/high-quality-screenshots-for-authors
~/.claude/skills/high-quality-screenshots-for-authors/scripts/install.sh
source ~/.zshrc
```

The installer adds one line to `~/.zshrc`, creates `~/Documents/Packt-screenshots`, and tells you
which of your screens can produce 2000 px shots. To update later: `git -C ~/.claude/skills/high-quality-screenshots-for-authors pull`.

### Make Claude always use it (optional)

Claude Code reads `~/.claude/CLAUDE.md` at the start of every session. This adds a two-line rule there,
once, so every model (Haiku too) loads the skill whenever you mention book screenshots:

```bash
grep -q high-quality-screenshots-for-authors ~/.claude/CLAUDE.md 2>/dev/null || cat >> ~/.claude/CLAUDE.md <<'EOF'

# Screenshots

When I take, check, file or send screenshots or figures for my book (or any publisher), first load the
`high-quality-screenshots-for-authors` skill with the Skill tool, then follow it.
EOF
```

Then just say "screenshot for chapter 5, figure 2" and Claude gives you the command to run.

## Take a screenshot

```bash
pshot
```

1. You get 3 seconds to switch to the window you want.
2. Drag a region. Press Space first to pick a whole window, or Esc to cancel.
3. It's saved in `~/Documents/Packt-screenshots` as a 300 dpi PNG, and checked:
   - big enough: one file, e.g. `figure_01.png`
   - smaller than 2000 px: `figure_01-snip.png` plus `figure_01-fullscreen.png`, the pair Packt asks for
4. The image (the snip, if there's a pair) is copied to the clipboard, ready to paste into your chapter.
   Don't want that? `export PSHOT_CLIPBOARD=0`.

The first time, macOS asks to let your terminal record the screen. Allow it and run `pshot` again.

**From Claude Code's prompt**, the `!` shell doesn't read `~/.zshrc`, so load the commands in the same line:

```
! source ~/.claude/skills/high-quality-screenshots-for-authors/scripts/pshot.zsh && pshot
```

**Packt file names.** Set your book code and chapter once per chapter:

```bash
export PSHOT_PREFIX=B12345_04     # files become B12345_04_01.png, B12345_04_02.png, ...
pshot
pshot B12345_04_07                # or name one yourself
```

It never overwrites a file. Other settings: `PSHOT_DIR` (folder), `PSHOT_DELAY` (seconds, default 3).

## Web pages and notebooks: Chrome, 3x sharper

Screen captures only have your screen's pixels. For anything in a browser (Jupyter, GitHub, docs),
Chrome can render at 3x:

1. Cmd+Option+I, then Cmd+Shift+M (device toolbar).
2. Size 1000 x 700. ⋮ › Add device pixel ratio › DPR 3.
3. Cmd+Shift+P, type `screenshot`, pick **Capture screenshot** (or **Capture area screenshot** for one part).
4. In the terminal: `pgrab B12345_04_01`. It takes the newest PNG from Downloads, renames it,
   moves it to the folder, sets 300 dpi and checks it. For an area capture, file it as
   `pgrab B12345_04_02-snip` and also capture the whole view as `pgrab B12345_04_02-fullscreen`.

## Check everything before sending

```bash
pcheck ~/Documents/Packt-screenshots/*.png
```

Every file should say **✓ meets Packt's rules**. Send the whole folder (originals, never JPG) to your editor.

## Tips

- Capture on a Retina laptop screen. A 1920 x 1080 monitor can never reach 2000 px; use the Chrome method there.
- Show only what the text talks about. Close other tabs, turn on Do Not Disturb, hide side panels.
- Keep personal data out: user names in paths, emails, keys, tokens.
- Charts made in code: export them at 300 dpi (shortest side at least 6.67 inches), not as screenshots.
- Text-only terminal output often reads better as a code block in the chapter.
