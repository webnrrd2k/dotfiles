;;; init.el --- Simple org-mode Emacs, started by the `org' command  -*- lexical-binding: t; -*-
;;
;; A small, separate Emacs setup just for org-mode: school TODOs, quick
;; capture and the agenda. Plain `emacs' still starts Doom, untouched; this
;; one runs as `emacs --init-directory ~/.config/emacs-org', which is what
;; the `org' script does.
;;
;; It only uses what ships with Emacs 30 (org, which-key, transient), so
;; there is nothing to download or update.
;;
;; The one key to remember: F5 opens a menu of everything below.

;;;; Where things are --------------------------------------------------------

(defvar my/org-dir (expand-file-name "~/Documents/school/usr/org/")
  "This semester's org files: one per course, plus inbox.org.
Every .org file directly in this folder (not sub-folders) feeds the agenda.
At the end of a semester, move the files to e.g. ../../2027/spring/org/.")

(setq org-directory my/org-dir
      org-default-notes-file (expand-file-name "inbox.org" my/org-dir)
      ;; A folder here means "every .org file in it", re-read each time, so a
      ;; new course file shows up in the agenda without editing this config.
      org-agenda-files (list my/org-dir))

;;;; Ordinary keys and a friendlier screen ----------------------------------

;; C-c copy (when text is selected), C-x cut, C-v paste, C-z undo.
;; With nothing selected, C-c and C-x still start Emacs/org key sequences.
(cua-mode 1)
(keymap-global-set "C-s" #'save-buffer)        ; save, like other programs
(keymap-global-set "C-f" #'isearch-forward)    ; find
(keymap-set isearch-mode-map "C-f" #'isearch-repeat-forward)  ; C-f again = next match
(keymap-global-set "C-S-z" #'undo-redo)        ; redo

(setq inhibit-startup-screen t
      use-short-answers t)                     ; y/n instead of yes/no
(menu-bar-mode 1)                              ; menus stay visible
(context-menu-mode 1)                          ; right-click menus, with Org items
(load-theme 'modus-vivendi t)                  ; dark, high-contrast built-in theme
(fido-vertical-mode 1)                         ; choices (courses, commands) shown as a list
(which-key-mode 1)                             ; after a prefix key, pop up what can follow
(setq which-key-idle-delay 0.5)

;; Files save themselves a few seconds after you stop typing, and reload if
;; something else changes them (e.g. a future Canvas sync).
(auto-save-visited-mode 1)
(global-auto-revert-mode 1)
(recentf-mode 1)                               ; File > Open Recent
(save-place-mode 1)                            ; reopen files where you left off

;; Keep backup and auto-save files out of the org folder (no more #file.org#).
(let ((cache (expand-file-name "emacs-org/" (or (getenv "XDG_CACHE_HOME") "~/.cache"))))
  (make-directory (expand-file-name "auto-save/" cache) t)
  (setq backup-directory-alist `(("." . ,(expand-file-name "backup/" cache)))
        auto-save-file-name-transforms `((".*" ,(expand-file-name "auto-save/" cache) t))))

;;;; Org basics --------------------------------------------------------------

(require 'org)
(require 'org-agenda)
(require 'org-capture)

(setq org-todo-keywords
      '((sequence "TODO(t)" "IN-PROGRESS(p)" "WAITING(w)" "|" "DONE(d)" "MISSED(m)"))
      org-log-done 'time                 ; note when something was finished
      org-support-shift-select t         ; shift+arrows select text, as elsewhere
      org-return-follows-link t          ; Enter opens links
      org-deadline-warning-days 14       ; show deadlines two weeks ahead
      org-agenda-skip-scheduled-if-done t
      org-agenda-skip-deadline-if-done t
      org-agenda-start-on-weekday nil    ; agenda starts today, not on Monday
      org-agenda-window-setup 'current-window
      ;; "Move to…" can target any heading (2 levels deep) in any course file.
      org-refile-targets '((org-agenda-files :maxlevel . 2))
      org-refile-use-outline-path 'file
      org-outline-path-complete-in-steps nil)

(add-hook 'org-mode-hook #'visual-line-mode)   ; wrap long lines at words

;;;; The dashboard (agenda view shown at startup) ----------------------------

(setq org-agenda-custom-commands
      '(("d" "Dashboard"
         ((agenda "" ((org-agenda-span 14)
                      (org-agenda-overriding-header "Next two weeks (overdue items show on today)")))
          (todo "IN-PROGRESS|WAITING"
                ((org-agenda-overriding-header "In progress / waiting")))
          (alltodo ""
                   ((org-agenda-overriding-header "TODOs with no date")
                    (org-agenda-skip-function
                     '(org-agenda-skip-entry-if 'scheduled 'deadline))))))))

(defun my/org-dashboard ()
  "Show the dashboard: the next two weeks, then undated TODOs."
  (interactive)
  (org-agenda nil "d"))

;;;; Picking a course --------------------------------------------------------

(defun my/org-files ()
  "The org files in `my/org-dir' (skipping hidden and #autosave# files)."
  (directory-files my/org-dir t "\\`[^.#].*\\.org\\'"))

(defun my/org-file-title (file)
  "FILE's #+TITLE, or its name if it has none."
  (with-temp-buffer
    (insert-file-contents file nil 0 2000)
    (if (re-search-forward "^#\\+TITLE:[ \t]*\\(.+\\)$" nil t)
        (string-trim (match-string 1))
      (file-name-base file))))

(defun my/org-pick-course ()
  "Ask which course (by title) and return its file. Used by capture."
  (let* ((choices (mapcar (lambda (f) (cons (my/org-file-title f) f)) (my/org-files)))
         (pick (completing-read "Which course? " choices nil t)))
    (cdr (assoc pick choices))))

;;;; Capture: add things quickly ---------------------------------------------
;; Each template asks for the course, then files the entry under a heading in
;; that course's file (the heading is created if it isn't there).

(setq org-capture-templates
      '(("a" "Assignment, with due date" entry
         (file+headline my/org-pick-course "Assignments")
         "* TODO %^{Assignment}\nDEADLINE: %^{Due date}t\n%?")
        ("t" "Test or quiz, with date and time" entry
         (file+headline my/org-pick-course "Tests & Quizzes")
         "* TODO TEST: %^{Test or quiz}\nDEADLINE: %^{When}T\n%?")
        ("k" "Task (into the inbox)" entry
         (file+headline org-default-notes-file "Tasks")
         "* TODO %^{Task}\n%?")
        ("n" "Note for a course" entry
         (file+headline my/org-pick-course "Notes")
         "* %^{Note title}\n%U\n%?")))

(defun my/org-capture-assignment () "Add an assignment." (interactive) (org-capture nil "a"))
(defun my/org-capture-test ()       "Add a test or quiz." (interactive) (org-capture nil "t"))
(defun my/org-capture-task ()       "Add a task to the inbox." (interactive) (org-capture nil "k"))
(defun my/org-capture-note ()       "Add a note to a course." (interactive) (org-capture nil "n"))

;;;; Commands that work the same in the agenda and in a file -----------------

(defun my/in-agenda-p () (derived-mode-p 'org-agenda-mode))

(defun my/org-mark-done ()
  "Mark the item at point DONE."
  (interactive)
  (if (my/in-agenda-p) (org-agenda-todo 'done) (org-todo 'done)))

(defun my/org-set-state ()
  "Pick a new state (TODO, IN-PROGRESS, WAITING, DONE, MISSED) for the item."
  (interactive)
  (call-interactively (if (my/in-agenda-p) #'org-agenda-todo #'org-todo)))

(defun my/org-set-deadline ()
  "Set the item's due date."
  (interactive)
  (call-interactively (if (my/in-agenda-p) #'org-agenda-deadline #'org-deadline)))

(defun my/org-set-schedule ()
  "Set the day you plan to work on the item."
  (interactive)
  (call-interactively (if (my/in-agenda-p) #'org-agenda-schedule #'org-schedule)))

(defun my/org-move ()
  "Move the item under another heading or course."
  (interactive)
  (call-interactively (if (my/in-agenda-p) #'org-agenda-refile #'org-refile)))

(defun my/org-open-course ()
  "Open a course file."
  (interactive)
  (find-file (my/org-pick-course)))

(defun my/org-open-inbox ()
  "Open the inbox."
  (interactive)
  (find-file org-default-notes-file))

(defun my/org-cheat-sheet ()
  "Show the handful of keys worth learning."
  (interactive)
  (with-help-window "*Org cheat sheet*"
    (princ "\
F5            the menu (everything is in there)
C-s  save     C-f  find     C-z  undo     C-S-z  redo
C-c / C-x / C-v   copy / cut / paste (with text selected)

In an org file
  TAB         fold / unfold the heading under the cursor
  S-TAB       fold / unfold everything
  M-RET       new heading
  M-left/right   promote / demote heading
  M-up/down      move heading up / down
  C-c C-t     change TODO state
  C-c C-d     set due date (deadline)
  C-c C-s     schedule
  C-c C-w     move (refile) to another heading

In the agenda
  n / p       next / previous line
  RET         go to the item in its file
  t           change TODO state
  f / b       forward / back in time      .   back to today
  r           refresh                     q   close

Anywhere
  C-c c       capture menu                C-c a   agenda menu
  C-g         cancel whatever is happening
")))

;;;; The F5 menu -------------------------------------------------------------

(require 'transient)

(transient-define-prefix my/org-menu ()
  "Everything for school TODOs, capture and the agenda."
  [["Add"
    ("a" "Assignment (due date)" my/org-capture-assignment)
    ("t" "Test or quiz"          my/org-capture-test)
    ("k" "Task (inbox)"          my/org-capture-task)
    ("n" "Note for a course"     my/org-capture-note)]
   ["See"
    ("d" "Dashboard"             my/org-dashboard)
    ("w" "Week view"             org-agenda-list)
    ("T" "All TODOs"             org-todo-list)
    ("o" "Open a course file"    my/org-open-course)
    ("i" "Open the inbox"        my/org-open-inbox)]
   ["This item"
    ("D" "Mark DONE"             my/org-mark-done)
    ("s" "Change state…"         my/org-set-state)
    ("l" "Set due date"          my/org-set-deadline)
    ("S" "Schedule"              my/org-set-schedule)
    ("m" "Move to…"              my/org-move)]
   ["Edit (in a file)"
    ("h" "New heading"           org-insert-heading-respect-content :if-mode org-mode)
    ("<" "Promote heading"       org-do-promote :if-mode org-mode :transient t)
    (">" "Demote heading"        org-do-demote  :if-mode org-mode :transient t)
    ("u" "Move heading up"       org-move-subtree-up   :if-mode org-mode :transient t)
    ("j" "Move heading down"     org-move-subtree-down :if-mode org-mode :transient t)]
   ["Other"
    ("x" "Save everything"       (lambda () (interactive) (save-some-buffers t)))
    ("?" "Cheat sheet"           my/org-cheat-sheet)
    ("q" "Close menu"            transient-quit-one)]])

(keymap-global-set "<f5>" #'my/org-menu)
(keymap-global-set "C-c c" #'org-capture)      ; the standard Emacs keys, too
(keymap-global-set "C-c a" #'org-agenda)

;;;; Startup -----------------------------------------------------------------

(make-directory my/org-dir t)

;; Open the dashboard unless files were named on the command line.
(add-hook 'emacs-startup-hook
          (lambda ()
            (unless (seq-some #'buffer-file-name (buffer-list))
              (my/org-dashboard)
              (delete-other-windows))))

;; In a window (not -nw), act as the "org" server, so running `org' again
;; brings this one forward instead of opening a second copy.
(require 'server)
(setq server-name "org")
(when (and initial-window-system (not (server-running-p server-name)))
  (server-start))

(defun my/org-raise ()
  "Bring this Emacs to the front on the dashboard (called by the `org' script)."
  (select-frame-set-input-focus (selected-frame))
  (my/org-dashboard))

;;; init.el ends here
