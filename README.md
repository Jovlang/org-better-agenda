# Org-Better-Agenda

Emacs package providing a custom `org-agenda` view with opinionated sorting and highlighting.

![Org-Better-Agenda demo](demo.png)

## Features

- **30-day agenda** starting today, with all-day events sorted before timed entries; the recommended config binds `V` to cycle through 7, 14, and 30 days
- **"Must do" section** — unfinished entries with deadlines, including headings without a TODO keyword; excludes `WAITING`. Shows overdue deadlines and deadlines within the next 365 days, sorted by the earlier of their scheduled date and deadline
- **"When I have time" section** — tasks without deadlines, scheduled dates, or active timestamps, excluding `WAITING` and `SOMEDAY`; `NEXT` tasks sort first
- **"When the universe has time" section** — all `WAITING` tasks, including dated ones
- **"When I feel like it" section** — all `SOMEDAY` tasks, in the final section
- Deadline countdowns such as `7d` or `-2d`, colored by urgency: up to 7 days (including overdue), 8–14 days, 15–90 days, and more than 90 days
- Custom faces for timed entries, all-day events, deadline dates, and scheduled dates
- Hides empty calendar dates and omits any agenda section with no entries
- Integrates with `org-modern` for styling when installed
- **Multilingual** — English, Norwegian, Italian, and German built in
- Optional recommended config with capture templates, keybindings, and Everforest-style colors

## Requirements

- Emacs 28.1+
- [Org mode](https://orgmode.org/) 9.5+
- Optional: [org-modern](https://github.com/minad/org-modern) for additional styling

## Installation

### MELPA

Once `org-better-agenda` is available on [MELPA](https://melpa.org/), add
the archive to your Emacs configuration if you haven't set it up yet.

```emacs-lisp
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
```

Run `M-x package-refresh-contents`, then
`M-x package-install RET org-better-agenda RET`. Open the view with
`M-x org-better-agenda`, which loads the package on first use. Use the
manual installation below until the package appears in the archive.

### Manual

Clone the repo and add it to your load path:

```emacs-lisp
(add-to-list 'load-path "/path/to/org-better-agenda")
(require 'org-better-agenda)
```

### use-package

```emacs-lisp
(use-package org-better-agenda
  :load-path "/path/to/org-better-agenda")
```

## Usage

Set the Org files to include in your agenda:

```emacs-lisp
(setq org-agenda-files '("~/org/tasks.org" "~/org/events.org"))
```

Open the view with:

```
M-x org-better-agenda
```

On load, the package registers `g` in the standard `M-x org-agenda`
dispatcher if the key is available. Add `(require 'org-better-agenda)` to
your init file to make the dispatcher entry available at startup.

Or bind it to a key:

```emacs-lisp
(global-set-key (kbd "C-c a") #'org-better-agenda)
```

### Task states

The package recognizes the literal TODO keywords `NEXT`, `WAITING`, and
`SOMEDAY`, but does not define them. To use those states, configure them in
Org before opening your files, for example:

```emacs-lisp
(setq org-todo-keywords
      '((sequence "TODO(t)" "NEXT(n)" "WAITING(w)" "SOMEDAY(s)" "|" "DONE(d)")))
```

The recommended capture templates create `TODO` tasks. The `t` template is
named "Someday task", but creates an undated `TODO`, so it appears in
"When I have time". Change its state to `SOMEDAY` to put it in
"When I feel like it".

## Customization

Use `M-x customize-group RET org-better-agenda RET`, or set these variables:

| Variable | Default | Effect |
|---|---|---|
| `org-better-agenda-span` | `30` | Calendar span in days; `V` cycles through 7, 14, and 30 |
| `org-better-agenda-show-upcoming-deadlines` | `t` | Show the "Must do" section; hiding it leaves calendar deadlines visible |
| `org-better-agenda-show-waiting` | `t` | Show the "When the universe has time" section of `WAITING` tasks |
| `org-better-agenda-show-someday` | `t` | Show the "When I feel like it" section of `SOMEDAY` tasks |
| `org-better-agenda-hide-tags` | `t` | Hide tags in this view |
| `org-better-agenda-must-do-deadline-days` | `365` | Maximum days ahead in "Must do"; `nil` shows all deadlines, and overdue deadlines remain visible |
| `org-better-agenda-language` | `'en` | Language for section headings, dates, and agenda labels |

For example:

```emacs-lisp
(setq org-better-agenda-span 14
      org-better-agenda-must-do-deadline-days 90)
```

Reopen with `M-x org-better-agenda` to use the current options. Run
`M-x org-better-agenda-setup` to update the registered `g` dispatcher command
after changing options with `setq`.

Date formatting, prefixes, tag visibility, the time grid, and styling apply
to the Org Better Agenda view. Its calendar shows deadlines on their due
dates, without advance warnings. The recommended config installs keybindings
in `org-agenda-mode-map`.

## Language

Set `org-better-agenda-language` before loading the package (or call
`org-better-agenda-setup` afterwards to apply the change):

```emacs-lisp
;; English (default)
(setq org-better-agenda-language 'en)

;; Norwegian
(setq org-better-agenda-language 'no)

;; Italian
(setq org-better-agenda-language 'it)

;; German
(setq org-better-agenda-language 'de)
```

You can customize `org-better-agenda-language-setup` to override translations
or add languages. `org-better-agenda-toggle-language` cycles through its entries.

## Recommended config

`recommended-config-for-org-better-agenda.el` is available in the Git
repository. Put it on your load path and load it after the main package:

```emacs-lisp
(require 'recommended-config-for-org-better-agenda)
```

Or with use-package:

```emacs-lisp
(use-package recommended-config-for-org-better-agenda
  :load-path "/path/to/org-better-agenda"
  :after org-better-agenda)
```

Or copy it into your init file to make changes as you see fit.

It provides:

- **Capture templates** for tasks and events
- **Keybindings** in `org-agenda-mode-map`
- **Everforest-style colors** for agenda views

### Capture templates

| Key | Description |
|---|---|
| `t` | Someday task |
| `d` | Task with deadline |
| `s` | Scheduled task |
| `b` | Scheduled task with deadline |
| `e` | Event |
| `w` | Weekly event |
| `m` | Monthly event |
| `y` | Yearly event |

Captured entries go to the file set by `org-better-agenda-inbox-file` (default: `~/inbox.org`), which is also added to `org-agenda-files`. Set it before loading the recommended config to use a different path:

```emacs-lisp
(setq org-better-agenda-inbox-file "~/org/inbox.org")
```

### Keybindings

All bindings below are installed by the recommended config in
`org-agenda-mode-map`. The main package provides the commands without binding keys:

| Key | Command |
|---|---|
| `V` | Cycle the calendar span through 7, 14, and 30 days |
| `W` | Toggle the Waiting (When the universe has time) section |
| `S` | Toggle the someday (When I feel like it) section |
| `d` | Set deadline (`org-agenda-deadline`) |
| `s` | Schedule (`org-agenda-schedule`) |
| `e` | Change timestamp at point (`org-agenda-date-prompt`) |
| `,` | Set tags (`org-agenda-set-tags`) |
| `T` | Toggle tag display |
| `D` | Toggle the upcoming deadlines (Must do) section |
| `L` | Cycle through available languages |

You can also run `M-x org-better-agenda-toggle-upcoming-deadlines`.
Set `org-better-agenda-show-upcoming-deadlines` to `nil` to hide this section
by default. Deadlines still appear in the calendar.

Use `W` or `M-x org-better-agenda-toggle-waiting` to toggle the `WAITING`
section. Set `org-better-agenda-show-waiting` to `nil` to hide it by default.
Dated `WAITING` entries still appear in the calendar.

Use `S` or `M-x org-better-agenda-toggle-someday` to toggle the `SOMEDAY`
section. Set `org-better-agenda-show-someday` to `nil` to hide it by default.

### Colors

Face settings are tuned for [Everforest](https://github.com/sainnhe/everforest)-style themes.

## Development

Run the ERT test suite from the repository directory:

```sh
emacs -Q --batch -L . -l test-org-better-agenda.el -f ert-run-tests-batch-and-exit
```

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
