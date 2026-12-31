# dotfiles

My bash configuration, Ghostty terminal config and personal scripts for Fedora.

## Layout

Each top-level folder mirrors `$HOME`:

| Folder | Installs to |
|---|---|
| `bash/.bashrc` | `~/.bashrc` |
| `bash/.bashrc.d/*.bash` | `~/.bashrc.d/` (sourced by `.bashrc`) |
| `bin/.local/bin/*` | `~/.local/bin/` |
| `ghostty/.config/ghostty/config.ghostty` | `~/.config/ghostty/config.ghostty` |
| `emacs-org/.config/emacs-org/init.el` | `~/.config/emacs-org/init.el` (see [org](#org-simple-emacs-for-org-mode)) |
| `doom/.config/doom/*.el` | `~/.config/doom/` (Doom Emacs config; see [Doom](#doom-emacs)) |

## Install

On a new machine:

```bash
sudo dnf install git     # if it's missing
git clone https://github.com/webnrrd2k/dotfiles.git ~/Documents/projects/webnrrd2k/dotfiles
~/Documents/projects/webnrrd2k/dotfiles/install.sh
source ~/.bashrc         # or open a new terminal
```

Then copy the `~/.bashrc.d/*.local.bash` files over from the old machine by
hand (see [Secrets](#secrets)), for example:

```bash
scp oldlaptop:~/.bashrc.d/*.local.bash ~/.bashrc.d/
```

`install.sh` symlinks each file into place, one by one. Anything already there
is renamed to `NAME.bak` first. Because files are linked individually, untracked
files in `~/.bashrc.d` and `~/.local/bin` (pip/uv shims, TinyTeX links, etc.)
are left alone. Edit the files in place as usual; the edits land in this repo.

The installed files are links into the clone, so keep the clone where it is.
If you move it, run `install.sh` again from the new location.

### cn

At the end, `install.sh` asks whether to download and build `cn`, the Rust
version of `dirname-clean`, from
[clean_dir_name](https://github.com/webnrrd2k/clean_dir_name). It needs cargo
(`sudo dnf install cargo`) and installs to `~/.local/bin`. Pass `--with-cn` or
`--no-cn` to skip the question.

### Updating

Run `git pull` in the clone. Changes to existing files take effect right away.
If the pull adds new files, run `install.sh` again to link them; files that are
already linked are skipped.

Cloning needs no login, but pushing from a new machine does: run
`gh auth login` or set up an SSH key first.

## Secrets

API keys and other machine-local settings go in `~/.bashrc.d/*.local.bash`.
`.bashrc` sources them like any other file, and `.gitignore` keeps them out
of the repo.

## Directory history

`bash/.bashrc.d/dirhistory.bash` records every command you run together with
the directory you typed it in, so you can later ask "what did I run in this
project?". Your normal `~/.bash_history` is untouched; this is an extra log.

It hooks `PROMPT_COMMAND` and appends one tab-separated line per command to
`~/.local/state/bash/dirhistory.tsv`:

```
time                 exit  directory              command
```

Commands that bash leaves out of history (e.g. ones starting with a space when
`HISTCONTROL` has `ignorespace`) are left out here too, which is handy for
anything containing a secret. Pressing Enter on an empty line logs nothing.

| Command | Shows |
|---|---|
| `dh` | commands run in the current directory |
| `dh DIR` | commands run in `DIR` |
| `dh -r [DIR]` | the same, plus every sub-directory (labelled `[sub/dir]`) |
| `dh -n 20 ...` | only the last 20 matches |
| Alt-h | fzf picker of this directory's commands; the pick goes on the command line |

Each line shows the time, the exit status (`0` = success) and the command:

```
2026-12-31 07:54:46    0  echo in-top
2026-12-31 07:54:46    1  [sub]  false
```

Notes: it only records from the moment it's installed; directories are stored
as you reached them, so a folder visited through a symlink is filed under the
symlink path; and the log is plain text, so `grep` works on it too.

## Ghostty

`ghostty/.config/ghostty/config.ghostty` is the config for the
[Ghostty](https://ghostty.org) terminal. Each setting is commented in the
file; in short:

| Setting | Effect |
|---|---|
| `background = 000000` | black background |
| `fullscreen = true` | new windows open full screen |
| `window-save-state = always` | restore windows on restart (macOS only for now) |
| ctrl+up | types `cd ..` and Enter |
| alt+arrows | move between splits |
| `copy-on-select = clipboard` | selecting text copies it to the clipboard |
| ctrl+c | copies if text is selected, otherwise interrupts as usual |

Reload a running Ghostty with ctrl+shift+, after editing. Check the file with
`ghostty +validate-config`.

## Doom Emacs

`doom/.config/doom/` holds the Doom Emacs config (`init.el` modules,
`config.el` settings, `packages.el`), so plain `emacs` gets the same setup
on every machine. Doom itself is installed separately into `~/.config/emacs`
(see the [Doom install guide](https://github.com/doomemacs/doomemacs#install)).
After changing `init.el` or `packages.el`, run `doom sync`; changes to
`config.el` only need an Emacs restart.

Customizations here: vim keys everywhere (`evil +everywhere`), centaur-tabs,
the agenda reading every `.org` file under `~/Documents/school/usr/org/`,
`C-c a` for the agenda, the menu bar, and opening full screen (F11 toggles).

## org: simple Emacs for org-mode

`org` starts a second, much smaller Emacs setup just for school TODOs,
capture and the agenda. Plain `emacs` still starts Doom, unchanged. The
config is `emacs-org/.config/emacs-org/init.el` (commented throughout); it
uses only what ships with Emacs 30, so there is nothing to install.

| Command | Does |
|---|---|
| `org` | open on the dashboard, or bring the running one to the front |
| `org FILE...` | open files in it |
| `org -nw` | run inside the terminal |

Inside it, **F5** opens a menu with everything: add an assignment, test,
task or note (it asks which course); dashboard, week view, all TODOs; mark
done, change state, set due date, schedule, move; and a cheat sheet (`?`).
Ordinary keys work: C-c / C-x / C-v copy, cut, paste with text selected,
C-z undo, C-s save, C-f find. Files save themselves a few seconds after you
stop typing, and backup/auto-save files go to `~/.cache/emacs-org/` instead
of the org folder.

**Files.** The agenda reads every `.org` file directly in
`~/Documents/school/usr/org/`: one file per course, `school_admin.org`
(financial aid, parking, registration, paperwork) and `inbox.org`. A new
course file shows up automatically. At the end of a semester, move the course
files to that semester's folder (e.g. `~/Documents/school/2027/spring/org/`);
`school_admin.org` and `inbox.org` stay.

The agenda also reads `~/Documents/org/work.org`: job tasks and hours.
F5 → Clock in / Clock out times a shift live (a running clock survives
quitting Emacs); F5 → Log a shift enters one afterwards (date, start, end,
note). Each shift becomes a heading under "Hours worked". F5 → Hours report
refreshes two tables at the end of the file: this week by day, and the last
8 weeks by week.

The dashboard (shown at startup) is the next two weeks of deadlines,
then anything IN-PROGRESS or WAITING, then TODOs with no date.

## Scripts

| Script | What it does |
|---|---|
| `note` | Tiny command-line note taker |
| `google2org` | Convert text copied from Google results into org-mode |
| `mdfm` | Markdown helper |
| `dirname-clean` | Clean text into a filesystem-friendly folder name (`cn` is the Rust version; see [cn](#cn)) |
| `rotate`, `pre.py`, `post.py`, `before.py`, `sandr.py` | Small text and filename utilities |
| `pyappend` | Append numbered entries or comments to a notes file: `pyappend notes.txt 'text'`, or pipe text in (`xsel -b \| pyappend notes.txt`). `-header H`, `-q` (number as `QUESTION N`), `-c` (comment on the last entry) |
| `slice` | Python-style slice of each input line: `echo abcdef \| slice '[2:5]'` → `cde` |
| `org` | Start the simple org-mode Emacs (see [org](#org-simple-emacs-for-org-mode)) |
| `rq` | Search the Recoll index and show matching lines in context with page numbers; `-o` opens the first hit in Okular at that page. Scanned PDFs are OCR'd into `~/.cache/rq/ocr` (`rq --build-ocr-cache` does all of `~/Documents/school` up front). Needs `recoll`, `poppler-utils`, `ocrmypdf` |

The Nautilus folder stack (`fstack`, `npush`, …) lives in its own repo:
[nautilus-folder-stack](https://github.com/webnrrd2k/nautilus-folder-stack).
