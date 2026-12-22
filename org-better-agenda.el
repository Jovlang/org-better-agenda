;;; org-better-agenda.el --- Custom org-agenda view -*- lexical-binding: t; -*-

;; SPDX-License-Identifier: GPL-3.0-or-later
;; Author: Jovlang <code@jovlang.net>
;; Assisted-by: Codex:GPT-6.2
;; Version: 0.1.0
;; URL: https://github.com/Jovlang/org-better-agenda
;; Package-Requires: ((emacs "28.1"))
;; Keywords: outlines, calendar

;;; Commentary:
;; Custom agenda view with opinionated sorting and highlighting.
;; Multilingual support (currently English, Norwegian, Italian, German).
;; Uses the Org mode bundled with Emacs.  Integrates with org-modern if available.

;;; Code:

(require 'org)
(require 'org-agenda)

;;; Customization group

(defgroup org-better-agenda nil
  "Customization for org-better-agenda."
  :group 'org-agenda
  :prefix "org-better-agenda-")

;;; Localization

(defcustom org-better-agenda-language-setup
  '((en . ((months        . ["" "January" "February" "March" "April" "May" "June"
                              "July" "August" "September" "October" "November" "December"])
           ;; Sunday = index 0 … Saturday = index 6, matching calendar-day-of-week
           (day-names     . ["Sunday" "Monday" "Tuesday" "Wednesday"
                              "Thursday" "Friday" "Saturday"])
           (deadline-label    . "Deadline")
           (scheduled-label   . "Scheduled")
           (deadline-today    . "Deadline:  ")
           (deadline-future   . "In %3d d.: ")
           (deadline-past     . "%2d d. ago: ")
           (scheduled-today   . "Scheduled: ")
           (scheduled-past    . "Sched.%2dx: ")
           (now-label         . "now")
           (deadline-header   . "Deadlines")
           (undated-header    . "Commitments")
           (waiting-header    . "Waiting for")
           (someday-header    . "Someday/Maybe")
           (view-title        . "Tasks")))
    (no . ((months        . ["" "januar" "februar" "mars" "april" "mai" "juni"
                              "juli" "august" "september" "oktober" "november" "desember"])
           (day-names     . ["Søndag" "Mandag" "Tirsdag" "Onsdag"
                              "Torsdag" "Fredag" "Lørdag"])
           (deadline-label    . "Frist")
           (scheduled-label   . "Planlagt")
           (deadline-today    . "Frist:     ")
           (deadline-future   . "Om %3d d.: ")
           (deadline-past     . "%2d d. siden: ")
           (scheduled-today   . "Planlagt:  ")
           (scheduled-past    . "Plan.%2dx: ")
           (now-label         . "nå")
           (deadline-header   . "Frister")
           (undated-header    . "Forpliktelser")
           (waiting-header    . "Venter")
           (someday-header    . "Muligheter")
           (view-title        . "Oppgaver")))
    (it . ((months        . ["" "gennaio" "febbraio" "marzo" "aprile" "maggio" "giugno"
                              "luglio" "agosto" "settembre" "ottobre" "novembre" "dicembre"])
           (day-names     . ["Domenica" "Lunedì" "Martedì" "Mercoledì"
                              "Giovedì" "Venerdì" "Sabato"])
           (deadline-label    . "Scadenza")
           (scheduled-label   . "Pianificato")
           (deadline-today    . "Scadenza:  ")
           (deadline-future   . "Fra %3d g.: ")
           (deadline-past     . "%2d g. fa:  ")
           (scheduled-today   . "Pianif.:   ")
           (scheduled-past    . "Pian.%2dx: ")
           (now-label         . "adesso")
           (deadline-header   . "Scadenze")
           (undated-header    . "Impegni")
           (waiting-header    . "In attesa")
           (someday-header    . "Possibilità")
           (view-title        . "Attività")))
    (de . ((months        . ["" "Januar" "Februar" "März" "April" "Mai" "Juni"
                              "Juli" "August" "September" "Oktober" "November" "Dezember"])
           (day-names     . ["Sonntag" "Montag" "Dienstag" "Mittwoch"
                              "Donnerstag" "Freitag" "Samstag"])
           (deadline-label    . "Frist")
           (scheduled-label   . "Geplant")
           (deadline-today    . "Frist:     ")
           (deadline-future   . "In %3d T.: ")
           (deadline-past     . "Vor %2d T.: ")
           (scheduled-today   . "Geplant:   ")
           (scheduled-past    . "Gep.%2dx:  ")
           (now-label         . "jetzt")
           (deadline-header   . "Fristen")
           (undated-header    . "Verpflichtungen")
           (waiting-header    . "Warten auf")
           (someday-header    . "Möglichkeiten")
           (view-title        . "Aufgaben"))))
  "Per-language string table for org-better-agenda.
Each entry is a cons of a language symbol and an alist of string keys.
Users can add new languages or override existing ones by customizing this
variable.  Required keys: months (vector of 13 strings, index 0 unused),
day-names (vector of 7 strings, Sunday first), deadline-label,
scheduled-label, deadline-today, deadline-future, deadline-past,
scheduled-today, scheduled-past, now-label, deadline-header,
undated-header, waiting-header, someday-header, view-title."
  :type 'alist
  :group 'org-better-agenda)

(defcustom org-better-agenda-language 'en
  "Language for agenda labels and date formatting.
Supported values are `en' (English), `no' (Norwegian),
`it' (Italian), and `de' (German).
After changing this interactively, call `org-better-agenda-setup' to apply."
  :type '(choice (const :tag "English" en)
                 (const :tag "Norwegian" no)
                 (const :tag "Italian" it)
                 (const :tag "German" de))
  :group 'org-better-agenda
  :set (lambda (sym val)
         (set-default sym val)
         (when (featurep 'org-better-agenda)
           (org-better-agenda-setup))))

(defcustom org-better-agenda-span 30
  "Number of days to show in the calendar, starting today."
  :type '(choice (const 7) (const 14) (const 30))
  :group 'org-better-agenda)

(defcustom org-better-agenda-show-upcoming-deadlines t
  "Whether to show the Deadlines section of upcoming and overdue deadlines."
  :type 'boolean
  :group 'org-better-agenda)

(defcustom org-better-agenda-show-waiting t
  "Whether to show the Waiting section of WAITING tasks."
  :type 'boolean
  :group 'org-better-agenda)

(defvaralias 'org-better-agenda-show-someday 'org-better-agenda-show-maybe)

(defcustom org-better-agenda-show-maybe t
  "Whether to show the section for SOMEDAY, MAYBE and SOMEDAY/MAYBE tasks."
  :type 'boolean
  :group 'org-better-agenda)

(defcustom org-better-agenda-hide-tags t
  "Whether to hide tags in the Org Better Agenda view."
  :type 'boolean
  :group 'org-better-agenda)

(defcustom org-better-agenda-must-do-deadline-days 365
  "Maximum days ahead to show deadline items in the Deadlines section.
Overdue deadlines are still shown.  Set to nil to show all deadlines."
  :type '(choice (const :tag "No limit" nil)
                 (integer :tag "Days"))
  :group 'org-better-agenda)

(defun org-better-agenda--str (key)
  "Return the localized string for KEY in `org-better-agenda-language'."
  (let ((table (alist-get org-better-agenda-language org-better-agenda-language-setup)))
    (alist-get key table)))

;;; Date formatting

(defun org-better-agenda-format-date (datestr)
  "Format Org DATESTR like <2026-04-04 Sat> as '4 April'.
Returns nil on any parse error so a bad timestamp never breaks the agenda."
  (when datestr
    (condition-case nil
        (let* ((ts (org-time-string-to-time datestr))
               (day (string-to-number (format-time-string "%d" ts)))
               (month (string-to-number (format-time-string "%m" ts))))
          (let ((month-name (aref (org-better-agenda--str 'months) month))
                (sep (if (memq org-better-agenda-language '(en it)) " " ". ")))
            (format "%d%s%s" day sep month-name)))
      (error nil))))

(defun org-better-agenda--days-until (datestr)
  "Return integer days from today until DATESTR, or nil on parse error."
  (when datestr
    (condition-case nil
        (- (org-time-string-to-absolute datestr)
           (time-to-days (current-time)))
      (error nil))))

(defun org-better-agenda--skip-current-subtree ()
  "Return the position after the current subtree for agenda skipping."
  (save-excursion
    (or (outline-next-heading) (goto-char (point-max)))
    (point)))

(defun org-better-agenda--skip-distant-deadline ()
  "Skip current entry when its DEADLINE is beyond the Deadlines deadline limit."
  (let ((deadline (org-entry-get nil "DEADLINE"))
        (limit org-better-agenda-must-do-deadline-days))
    (when (and deadline limit)
      (let ((days (org-better-agenda--days-until deadline)))
        (when (and days (> days limit))
          (org-better-agenda--skip-current-subtree))))))

(defun org-better-agenda--skip-deadline-entry ()
  "Skip completed or WAITING entries and deadlines beyond the Deadlines limit."
  (if (or (org-entry-is-done-p)
          (equal (org-get-todo-state) "WAITING"))
      (org-better-agenda--skip-current-subtree)
    (org-better-agenda--skip-distant-deadline)))

(defun org-better-agenda-entry-date-info ()
  "Return readable DEADLINE/SCHEDULED info for the current agenda entry.
Shows both dates when present, separated by \" · \"."
  (let* ((el       (org-element-at-point))
         (dl-ts    (org-element-property :deadline el))
         (sc-ts    (org-element-property :scheduled el))
         (deadline  (when dl-ts (org-element-property :raw-value dl-ts)))
         (scheduled (when sc-ts (org-element-property :raw-value sc-ts)))
         (dl-label (org-better-agenda--str 'deadline-label))
         (sc-label (org-better-agenda--str 'scheduled-label))
         (parts
          (delq nil
                (list
                 (when scheduled
                   (format "%s: %s" sc-label (org-better-agenda-format-date scheduled)))
                 (when deadline
                   (format "%s: %s" dl-label (org-better-agenda-format-date deadline)))))))
    (string-join parts " · ")))

(defun org-better-agenda-entry-days-left ()
  "Return the deadline countdown for the current entry."
  (let* ((timestamp (org-element-property :deadline (org-element-at-point)))
         (deadline (when timestamp (org-element-property :raw-value timestamp))))
    (if-let* ((days (org-better-agenda--days-until deadline)))
        (format "%3s" (format "%dd" days))
      "")))

;;; Agenda date header

(defun org-better-agenda-format-date-header (date)
  "Format DATE for the `org-agenda' date header using the current language.
DATE is a calendar list (MONTH DAY YEAR).  Mirrors the layout of
`org-agenda-format-date-aligned' but uses localized day and month names."
  (require 'cal-iso)
  (let* ((day         (cadr date))
         (day-of-week (calendar-day-of-week date))
         (month       (car date))
         (year        (nth 2 date))
         (iso-week    (org-days-to-iso-week
                       (calendar-absolute-from-gregorian date)))
         (day-name    (aref (org-better-agenda--str 'day-names) day-of-week))
         (month-name  (aref (org-better-agenda--str 'months) month))
         (weekstring  (if (= day-of-week 1)
                          (format " W%02d" iso-week)
                        ""))
         (day-str     (if (memq org-better-agenda-language '(en it))
                          (format "%2d" day)
                        (format "%d." day))))
    (format "%-8s %s %s %4d%s"
            day-name day-str month-name year weekstring)))

;;; Sorting

(defconst org-better-agenda--possibility-keywords
  '("SOMEDAY" "MAYBE" "SOMEDAY/MAYBE")
  "TODO keywords grouped in the Someday/Maybe section.")

(defun org-better-agenda-entry-earliest-date ()
  "Return earliest of DEADLINE and SCHEDULED for current entry, or nil."
  (let* ((deadline (org-entry-get nil "DEADLINE"))
         (scheduled (org-entry-get nil "SCHEDULED"))
         (times (mapcar #'org-time-string-to-time
                        (delq nil (list deadline scheduled)))))
    (when times
      (car (sort times #'time-less-p)))))

(defun org-better-agenda--marker-from-entry (entry)
  "Return Org marker from agenda ENTRY string."
  (or (get-text-property 0 'org-marker entry)
      (get-text-property 0 'org-hd-marker entry)))

(defun org-better-agenda-cmp-earliest-date (a b)
  "Compare agenda entries A and B by earliest relevant date."
  (let ((ma (org-better-agenda--marker-from-entry a))
        (mb (org-better-agenda--marker-from-entry b))
        ta tb)
    (setq ta
          (when (and ma (marker-buffer ma))
            (with-current-buffer (marker-buffer ma)
              (goto-char ma)
              (org-better-agenda-entry-earliest-date))))
    (setq tb
          (when (and mb (marker-buffer mb))
            (with-current-buffer (marker-buffer mb)
              (goto-char mb)
              (org-better-agenda-entry-earliest-date))))
    (cond
     ((and ta tb)
      (cond
       ((time-less-p ta tb) -1)
       ((time-less-p tb ta) 1)
       (t nil)))
     (ta -1)
     (tb 1)
     (t nil))))

(defun org-better-agenda-cmp-waiting-last (a b)
  "Sort WAITING entries after other tasks in agenda entries A and B."
  (let ((wa (equal (get-text-property 0 'todo-state a) "WAITING"))
        (wb (equal (get-text-property 0 'todo-state b) "WAITING")))
    (cond
     ((eq wa wb) nil)
     (wa 1)
     (t -1))))

(defun org-better-agenda-cmp-todo-state (a b)
  "Sort NEXT first and possibilities last among TODO entries A and B."
  (let* ((rank (lambda (entry)
                 (let ((state (get-text-property 0 'todo-state entry)))
                   (cond ((equal state "NEXT") 0)
                         ((member state org-better-agenda--possibility-keywords) 2)
                         (t 1)))))
         (ra (funcall rank a))
         (rb (funcall rank b)))
    (cond
     ((< ra rb) -1)
     ((> ra rb) 1)
     (t nil))))

(defun org-better-agenda-cmp-allday-first (a b)
  "Compare agenda entries A and B, sorting all-day entries first."
  (let ((ta (get-text-property 0 'time-of-day a))
        (tb (get-text-property 0 'time-of-day b)))
    (cond
     ((and (null ta) (null tb)) nil)
     ((null ta) -1)
     ((null tb) 1)
     (t nil))))

;;; Custom faces

(defface org-better-agenda-time-face
  '((t :inherit font-lock-type-face :weight bold))
  "Face for timed agenda entries.")

(defface org-better-agenda-allday-face
  '((t :inherit font-lock-string-face :slant italic))
  "Face for all-day agenda entries.")

(defface org-better-agenda-deadline-date-face
  '((t :inherit error :weight bold))
  "Face for deadline dates in custom agenda sections.")

(defface org-better-agenda-days-urgent-face
  '((t :foreground "#e05050" :weight bold))
  "Nd countdown face for deadlines within 7 days.")

(defface org-better-agenda-days-soon-face
  '((t :foreground "#e0a000" :weight bold))
  "Nd countdown face for deadlines within 8–14 days.")

(defface org-better-agenda-days-later-face
  '((t :foreground "#8a8a6a" :weight bold))
  "Nd countdown face for deadlines 15–90 days away.")

(defface org-better-agenda-distant-deadline-face
  '((t :foreground "#888888"))
  "Nd countdown face for deadlines more than 90 days away.")

(defface org-better-agenda-scheduled-date-face
  '((t :inherit font-lock-type-face :weight bold))
  "Face for scheduled dates in custom agenda sections.")

;;; Highlighting

(defun org-better-agenda-highlight-times ()
  "Highlight time ranges at the start of agenda lines."
  (save-excursion
    (goto-char (point-min))
    (while (re-search-forward
            "^  +\\([0-9]\\{1,2\\}:[0-9]\\{2\\}\\(?:-[0-9]\\{1,2\\}:[0-9]\\{2\\}\\)?\\)"
            nil t)
      (put-text-property (match-beginning 1) (match-end 1)
                         'face 'org-better-agenda-time-face))))

(defun org-better-agenda-highlight-allday ()
  "Highlight all-day agenda entries.
Uses the `time-of-day' text property rather than layout heuristics."
  (save-excursion
    (goto-char (point-min))
    (while (not (eobp))
      (let ((bol (line-beginning-position)))
        (when (and (eq (get-text-property bol 'org-agenda-type) 'agenda)
                   (null (get-text-property bol 'time-of-day))
                   (get-text-property bol 'org-marker))
          (let ((state (get-text-property bol 'todo-state))
                (end (line-end-position)))
            ;; Leave Org's keyword face intact between the prefix and title.
            (when (and state (not (equal org-agenda-todo-keyword-format ""))
                       (search-forward (format org-agenda-todo-keyword-format state)
                                       end t))
              (put-text-property bol (match-beginning 0)
                                 'face 'org-better-agenda-allday-face))
            (put-text-property (point) end 'face 'org-better-agenda-allday-face))))
      (forward-line 1))))

(defun org-better-agenda-highlight-date-info ()
  "Highlight date parts in deadline/scheduled agenda prefixes."
  (let ((dl-re (regexp-quote (org-better-agenda--str 'deadline-label)))
        (sc-re (regexp-quote (org-better-agenda--str 'scheduled-label))))
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward
              (format "\\(%s:\\) \\([0-9]+\\.? [[:alpha:]]+\\)" dl-re)
              nil t)
        (put-text-property (match-beginning 1) (match-end 1) 'face 'default)
        (put-text-property (match-beginning 2) (match-end 2)
                           'face 'org-better-agenda-deadline-date-face)))
    (save-excursion
      (goto-char (point-min))
      (while (re-search-forward
              (format "\\(%s:\\) \\([0-9]+\\.? [[:alpha:]]+\\)" sc-re)
              nil t)
        (put-text-property (match-beginning 1) (match-end 1) 'face 'default)
        (put-text-property (match-beginning 2) (match-end 2)
                           'face 'org-better-agenda-scheduled-date-face)))))

(defun org-better-agenda-highlight-days-left ()
  "Color Deadlines countdowns by urgency, using grey over 90 days away."
  (save-excursion
    (goto-char (point-min))
    (while (re-search-forward "\\( *\\(-?[0-9]+\\)d\\)\\b" nil t)
      (when (eq (get-text-property (line-beginning-position) 'org-agenda-type) 'tags)
        (let* ((days (string-to-number (match-string 2)))
               (face (cond ((<= days 7)  'org-better-agenda-days-urgent-face)
                           ((<= days 14) 'org-better-agenda-days-soon-face)
                           ((<= days 90) 'org-better-agenda-days-later-face)
                           (t            'org-better-agenda-distant-deadline-face))))
          (put-text-property (match-beginning 1) (match-end 1) 'face face))))))

;;; Finalize hook

(defun org-better-agenda-finalize ()
  "Apply custom styling after agenda generation."
  (org-better-agenda-highlight-allday)
  (when (and (require 'org-modern nil t)
             (fboundp 'org-modern-agenda))
    (org-modern-agenda))
  (org-better-agenda-highlight-times)
  (org-better-agenda-highlight-date-info)
  (org-better-agenda-highlight-days-left))

;;; Language cycling

(defun org-better-agenda-cycle-languages ()
  "Cycle through available languages and refresh the agenda."
  (interactive)
  (let* ((langs (mapcar #'car org-better-agenda-language-setup))
         (next (cadr (member org-better-agenda-language langs)))
         (new-lang (or next (car langs))))
    (setq org-better-agenda-language new-lang)
    (org-better-agenda-setup)
    (org-better-agenda)
    (message "Language switched to %s" new-lang)))

(define-obsolete-function-alias 'org-better-agenda-toggle-language
  #'org-better-agenda-cycle-languages "0.1.0")

;;; Tags toggle

(defun org-better-agenda-cycle-span ()
  "Cycle the calendar span through 7, 14, and 30 days and refresh."
  (interactive)
  (setq org-better-agenda-span
        (or (cadr (memq org-better-agenda-span '(7 14 30))) 7))
  (org-better-agenda-setup)
  (org-better-agenda)
  (message "Agenda span: %d days" org-better-agenda-span))

(defun org-better-agenda-toggle-upcoming-deadlines ()
  "Toggle the Deadlines deadlines section and refresh the agenda."
  (interactive)
  (setq org-better-agenda-show-upcoming-deadlines
        (not org-better-agenda-show-upcoming-deadlines))
  (org-better-agenda-setup)
  (org-better-agenda))

(defun org-better-agenda-toggle-tags ()
  "Toggle tag display in the Org Better Agenda view and refresh."
  (interactive)
  (setq org-better-agenda-hide-tags (not org-better-agenda-hide-tags))
  (if (get-text-property (point-min) 'org-better-agenda-view)
      (org-agenda-redo-all)
    (org-better-agenda)))

(defun org-better-agenda-toggle-waiting ()
  "Toggle the WAITING section and refresh the agenda."
  (interactive)
  (setq org-better-agenda-show-waiting
        (not org-better-agenda-show-waiting))
  (org-better-agenda-setup)
  (org-better-agenda))

(defun org-better-agenda-toggle-maybe ()
  "Toggle the Someday/Maybe section and refresh the agenda."
  (interactive)
  (setq org-better-agenda-show-maybe
        (not org-better-agenda-show-maybe))
  (org-better-agenda-setup)
  (org-better-agenda))

(defalias 'org-better-agenda-toggle-someday #'org-better-agenda-toggle-maybe)

;;; Custom commands

;; Org treats "/" as a separator in /! filters.  Quoted TODO property
;; values match the entire keyword, including a literal slash.
(defconst org-better-agenda--possibility-terms
  (mapcar (lambda (keyword) (format "TODO=%S" keyword))
          org-better-agenda--possibility-keywords)
  "Org match terms for including or excluding possibilities.")

(defun org-better-agenda--nonempty-block (renderer)
  "Run RENDERER, retaining any nonempty agenda block.
RENDERER is a function followed by its arguments."
  (widen)
  (let ((start (point-max)))
    (apply (car renderer) (cdr renderer))
    ;; Org narrows to the block after inserting its separator.
    (unless (or (text-property-not-all (point-min) (point-max) 'org-hd-marker nil)
                (text-property-not-all (point-min) (point-max) 'org-marker nil)
                (save-excursion
                  (goto-char (point-min))
                  (text-property-search-forward 'type "diary" t)))
      (widen)
      (let ((inhibit-read-only t))
        (delete-region start (point-max))))))

(defun org-better-agenda--finish-view (_match)
  "Identify this agenda buffer and leave room for Org's redo property."
  (widen)
  (let ((inhibit-read-only t))
    (when (= (point-min) (point-max))
      (insert "\n"))
    (put-text-property (point-min) (1+ (point-min))
                       'org-better-agenda-view t)))

;; Agenda task sections:
;; - Deadlines: unfinished entries with a deadline, excluding WAITING.
;;   Includes overdue deadlines and future deadlines within the configured horizon.
;; - Undated: tasks without deadlines, scheduled dates, or active timestamps,
;;   excluding WAITING and possibilities.
;; - Waiting: tasks with the WAITING state.
;; - Someday/Maybe: all possibilities, including dated tasks.
(defun org-better-agenda--build-command ()
  "Return the \"g\" agenda command spec for the current language."
  `("g" ,(org-better-agenda--str 'view-title)
    ((org-better-agenda--nonempty-block '(call-interactively org-agenda-list)
      ((org-agenda-span ,org-better-agenda-span)
       (org-agenda-start-day "+0d")
       (org-agenda-start-on-weekday nil)
       (org-agenda-overriding-header "")
       (org-agenda-entry-types '(:deadline :scheduled :timestamp :sexp))
       (org-agenda-cmp-user-defined #'org-better-agenda-cmp-allday-first)
       (org-agenda-sorting-strategy '(user-defined-up time-up))))
     ,@(when org-better-agenda-show-upcoming-deadlines
         `((org-better-agenda--nonempty-block
            (list #'org-tags-view current-prefix-arg "+DEADLINE<>\"\"")
            ((org-agenda-overriding-header
              ,(org-better-agenda--str 'deadline-header))
             (org-agenda-skip-function
              #'org-better-agenda--skip-deadline-entry)
             (org-agenda-sorting-strategy
              '(deadline-up priority-down category-keep))))))
     (org-better-agenda--nonempty-block
      '(org-tags-view (4)
        ,(concat "-DEADLINE<>\"\"-SCHEDULED<>\"\"-TIMESTAMP<>\"\"-"
                 (string-join org-better-agenda--possibility-terms "-")
                 "/!-WAITING"))
      ((org-agenda-overriding-header
        ,(org-better-agenda--str 'undated-header))
       (org-agenda-cmp-user-defined
        #'org-better-agenda-cmp-todo-state)
       (org-agenda-sorting-strategy
        '(user-defined-up priority-down category-keep))))
     ,@(when org-better-agenda-show-waiting
         `((org-better-agenda--nonempty-block '(org-tags-view (4) "/!WAITING")
            ((org-agenda-overriding-header
              ,(org-better-agenda--str 'waiting-header))
             (org-agenda-sorting-strategy
              '(priority-down category-keep))))))
     ,@(when org-better-agenda-show-maybe
         `((org-better-agenda--nonempty-block
            '(org-tags-view (4) ,(string-join org-better-agenda--possibility-terms "|"))
            ((org-agenda-overriding-header
              ,(org-better-agenda--str 'someday-header))
             (org-agenda-sorting-strategy
              '(priority-down category-keep))))))
     (org-better-agenda--finish-view nil))
    ((org-agenda-show-all-dates nil)
     (org-agenda-skip-scheduled-if-done t)
     (org-agenda-skip-deadline-if-done t)
     (org-deadline-warning-days 0)
     (org-agenda-block-separator ?─)
     (org-agenda-tags-column 45)
     (org-agenda-remove-tags org-better-agenda-hide-tags)
     (org-agenda-format-date #'org-better-agenda-format-date-header)
     (org-agenda-current-time-string
      (format "◀ %s ──────────" (org-better-agenda--str 'now-label)))
     (org-agenda-deadline-leaders
      (mapcar #'org-better-agenda--str
              '(deadline-today deadline-future deadline-past)))
     (org-agenda-scheduled-leaders
      (mapcar #'org-better-agenda--str '(scheduled-today scheduled-past)))
     (org-agenda-time-grid
      '((daily today require-timed)
        (800 1200 1600 2000)
        "  ·  "
        "────────────────"))
     (org-agenda-prefix-format
      '((agenda . "  %-12t %s")
        (todo   . " %i ")
        (tags   . " %i %(org-better-agenda-entry-days-left) ")
        (search . " %i ")))
     (org-agenda-finalize-hook
      (cons #'org-better-agenda-finalize org-agenda-finalize-hook)))))

(defun org-better-agenda-setup ()
  "Register or update this package's \"g\" command in `org-agenda'.
Keep an existing \"g\" command defined by the user."
  (interactive)
  (let ((command (assoc "g" org-agenda-custom-commands)))
    (cond
     ((null command)
      (push (org-better-agenda--build-command) org-agenda-custom-commands))
     ((and (listp (nth 2 command))
           (assq 'org-better-agenda--finish-view (nth 2 command)))
      (setq org-agenda-custom-commands
            (cons (org-better-agenda--build-command)
                  (remove command org-agenda-custom-commands)))))))

;;; Entry point

;;;###autoload
(defun org-better-agenda ()
  "Open the Org Better Agenda view."
  (interactive)
  (let ((org-agenda-custom-commands (list (org-better-agenda--build-command))))
    (org-agenda nil "g")))

;;; Initialize

(org-better-agenda-setup)

(provide 'org-better-agenda)
;;; org-better-agenda.el ends here
