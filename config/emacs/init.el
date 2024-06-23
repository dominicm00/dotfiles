;;; init.el -*- lexical-binding: t; -*-

(defvar elpaca-installer-version 0.7)
(defvar elpaca-directory (expand-file-name "elpaca/" user-emacs-directory))
(defvar elpaca-builds-directory (expand-file-name "builds/" elpaca-directory))
(defvar elpaca-repos-directory (expand-file-name "repos/" elpaca-directory))
(defvar elpaca-order '(elpaca :repo "https://github.com/progfolio/elpaca.git"
                       :ref nil :depth 1
                       :files (:defaults "elpaca-test.el" (:exclude "extensions"))
                       :build (:not elpaca--activate-package)))
(let* ((repo  (expand-file-name "elpaca/" elpaca-repos-directory))
       (build (expand-file-name "elpaca/" elpaca-builds-directory))
       (order (cdr elpaca-order))
       (default-directory repo))
  (add-to-list 'load-path (if (file-exists-p build) build repo))
  (unless (file-exists-p repo)
    (make-directory repo t)
    (when (< emacs-major-version 28) (require 'subr-x))
    (condition-case-unless-debug err
        (if-let ((buffer (pop-to-buffer-same-window "*elpaca-bootstrap*"))
                 ((zerop (apply #'call-process `("git" nil ,buffer t "clone"
                                                 ,@(when-let ((depth (plist-get order :depth)))
                                                     (list (format "--depth=%d" depth) "--no-single-branch"))
                                                 ,(plist-get order :repo) ,repo))))
                 ((zerop (call-process "git" nil buffer t "checkout"
                                       (or (plist-get order :ref) "--"))))
                 (emacs (concat invocation-directory invocation-name))
                 ((zerop (call-process emacs nil buffer nil "-Q" "-L" "." "--batch"
                                       "--eval" "(byte-recompile-directory \".\" 0 'force)")))
                 ((require 'elpaca))
                 ((elpaca-generate-autoloads "elpaca" repo)))
            (progn (message "%s" (buffer-string)) (kill-buffer buffer))
          (error "%s" (with-current-buffer buffer (buffer-string))))
      ((error) (warn "%s" err) (delete-directory repo 'recursive))))
  (unless (require 'elpaca-autoloads nil t)
    (require 'elpaca)
    (elpaca-generate-autoloads "elpaca" repo)
    (load "./elpaca-autoloads")))
(add-hook 'after-init-hook #'elpaca-process-queues)
(elpaca `(,@elpaca-order))

;; Install use-package support
(elpaca elpaca-use-package
        ;; Enable :elpaca use-package keyword.
        (elpaca-use-package-mode)
        ;; Assume :elpaca t unless otherwise specified.
        (setq elpaca-use-package-by-default t))

;; Block until current queue processed.
(elpaca-wait)

;; Reduce startup time for machines from the last decade
(setq gc-cons-threshold 1000000000)
(add-hook 'elpaca-after-init-hook #'(lambda ()
                                      ;; restore after startup
                                      (setq gc-cons-threshold 800000)))

;; Benchmark startup
(if (featurep 'benchmark-init)
    (add-hook 'elpaca-after-init-hook 'benchmark-init/deactivate))


;; Install benchmark-init if it does not exist
(use-package benchmark-init)

(use-package s :demand t)
(use-package f :demand t)
(use-package dash :demand t)
(use-package hydra :demand t)

;; Keep emacs clean!
(use-package no-littering
  :demand t
  :config (no-littering-theme-backups))

;; Block until libraries available
(elpaca-wait)

(defvar dm/profile "~/.guix-home/profile/"
  "Path to guix profile with installed applications.")
(defvar dm/files-directory "~/Files/"
  "Path to synced files directory.")
(defvar dm/org-directory "~/Files/Org/"
  "Path to org mode files.")
(defvar dm/org-roam-directory "~/Files/Org/roam/"
  "Path to org-roam files.")
(defvar dm/org-attach-directory "~/Files/Org/.attach/"
  "Path to org attachments.")

(defvar dm/org-inbox-file "Inbox.org"
  "Org file for generic inbox items.")
(defvar dm/org-calendar-file "Calendar.org"
  "Org file for calendar events.")
(defvar dm/org-todo-file "Do.org"
  "Org file for generic TODOs.")
(defvar dm/org-agenda-files
  `(,dm/org-inbox-file ,dm/org-calendar-file ,dm/org-todo-file)
  "Top-level org files to include in agenda.
Org-roam files can still be included automatically.")

(defvar dm/elfeed-file "elfeed.org"
  "Org file for RSS feed links.")

(defvar dm/zotero-bibliography "~/Zotero/library.bib"
  "Path to synced Zotero bibliography.")
(defvar dm/zotero-styles "~/Zotero/styles"
  "Path to Zotero styles directory.")

(defvar dm/sourcehut-username "dominicm"
  "Username for sr.ht.")

(setq user-full-name "Dominic Martinez"
      user-mail-address "dom@dominicm.dev")

;; Make necessary directories
(dolist (dir '("backups" "saves" "undo"))
  (mkdir (f-join "~/.emacs.d/" dir) t))

;; This shouldn't even be a config
(setq global-auto-revert-non-file-buffers t)
(global-auto-revert-mode)

;; Bruh, 8?
(setq tab-width 4)

;; Save my bacon
(setq delete-by-moving-to-trash t)
(auto-save-visited-mode)
(setq backup-by-copying t
      ;; versioned backups
      version-control t
      delete-old-versions t)

;; Remove annoying/useless warnings
(setq byte-compile-warnings nil
      native-comp-async-report-warnings-errors nil)

;; I know emacs, I know
(setq inhibit-startup-screen t)
(setq vc-follow-symlinks t)

;; Praise spaces
(setq indent-tabs-mode nil)

;; Emacs 28: Hide commands in M-x which do not apply to the current mode.
;; Corfu commands are hidden, since they are not supposed to be used via M-x.
(setq read-extended-command-predicate
      #'command-completion-default-include-p)

;; From https://www.emacswiki.org/emacs/UnfillParagraph
;; Stefan Monnier <foo at acm.org>. It is the opposite of fill-paragraph
(defun unfill-paragraph (&optional region)
  "Takes a multi-line paragraph and makes it into a single line of text."
  (interactive (progn (barf-if-buffer-read-only) '(t)))
  (let ((fill-column (point-max))
        ;; This would override `fill-column' if it's an integer.
        (emacs-lisp-docstring-fill-column t))
    (fill-paragraph nil region)))

(bind-keys
 ;; swap `set-fill-column' and `find-file'
 ("C-x C-f" . set-fill-column)
 ("C-x f" . find-file)
 ;; swap `save-some-buffers' and `save-buffer'
 ("C-x C-s" . save-some-buffers)
 ("C-x s" . save-buffer))

(bind-keys
 :prefix "C-c o"
 :prefix-map dm/open-map)

;; let's get encryption established
(setenv "GPG_AGENT_INFO" nil)  ;; use emacs pinentry
(setq auth-source-debug t)

;; Emacs file encryption
(use-package epg
  :elpaca nil
  :config
  (setq auth-source-debug t
        epg-gpg-program "gpg2"
        epg-pinentry-mode 'loopback))

;; Authinfo
(use-package auth-source
  :elpaca nil
  :config
  ;; Get synced encrypted secrets
  (add-to-list 'auth-sources "~/.dotfiles/secrets/authinfo.gpg"))

;; Encrypt anything with the :crypt: tag
(use-package org-crypt
  :elpaca nil ;; Built-in
  :config
  (org-crypt-use-before-save-magic)
  (setq org-crypt-key
        "44F2D37ED666838793A3CCD1A3DCD91F4C759B63"))

(defun transform-square-brackets (string)
  "Transforms [ into ( and ] into ) in a given string."
  (subst-char-in-string
   ?\[ ?\( (subst-char-in-string ?\] ?\) string)))

(defun dm/find-note ()
  "Open a top-level note in `org-directory'."
  (interactive)
  (let* ((all-notes (directory-files org-directory nil "^.*\\.org$"))
         (note (completing-read "Note: " all-notes))
         (note-file (f-join org-directory note)))
    (find-file note-file)))

(use-package org
  :elpaca nil
  :demand t
  :config
  (bind-keys
   :map dm/open-map
   ("a" . org-agenda))
  (bind-keys
   :prefix "C-c n"
   :prefix-map dm/notes-map
   ("f" . dm/find-note))

  (setq
   org-directory dm/org-directory
   org-attach-id-dir dm/org-attach-directory

   org-refile-targets
   `((("Calendar.org" "Do.org" "Someday.org") . (:maxlevel . 2)))

   ;; No :ATTACH: tag
   org-attach-auto-tag nil
   ;; Store link to attached location, not original location
   org-attach-store-link-p 'attached
   ;; TODO: Not sure if we should turn it on?
   ;; Should all headings have their own ID or not?
   org-attach-use-inheritance t
   ;; Better indentation
   org-startup-indented t
   org-src-preserve-indentation nil
   org-edit-src-content-indentation 0
   org-return-follows-link t

   org-log-done 'time

   org-todo-keywords
   '((sequence "TODO(t)"
      "PROJ(p)"
      "EVNT(e)"
      "STRT(s@)"
      "HOLD(h@)"
      "|"
      "DONE(d)"
      "KILL(k)")
     (sequence "WRITE(w)"
               "LEARN(l)"
               "DRILL(r)"
               "|")))

  ;; GTD Files
  (setq org-agenda-files dm/org-agenda-files
        org-agenda-file-regexp (rx (and
                                    (not ".")
                                    (or (and (*? anything) ".org")
                                        (and (* "[:digit:]")))))
        org-archive-location "::* Archive")

  (setq org-confirm-babel-evaluate nil)

  (org-babel-do-load-languages
   'org-babel-load-languages
   '((C . t)
     (shell . t)
     (python . t)
     (gnuplot . t)
     (latex . t)))

  (setq org-babel-python-command "python3")

  (setq org-capture-templates
        `(("i" "Inbox" entry (file ,(f-join org-directory dm/org-inbox-file))
           "* %?
Captured on: %U")
          ("n" "Note" entry (file ,(f-join org-directory dm/org-inbox-file))
           "* %^{Title}
\#+BEGIN_QUOTE
%i
\#+END_QUOTE
%?\n")
          ("s" "Store link" entry (file ,(f-join org-directory dm/org-inbox-file))
           "* %a
Captured on: %U"
           :immediate-finish t)

          ("G" "Generated captures from external applications")
          ("GB" "Bookmarklet" entry (file ,(f-join org-directory dm/org-inbox-file))
           "* \
[[%:link][%(transform-square-brackets\"%:description\")]]
Captured on: %U"
           :immediate-finish t)))

  ;; Fix inline latex scaling
  (if (and (display-pixel-width) (display-mm-width))
      (let* ((dpi (/ (display-pixel-width) (/ (display-mm-width) 25.4)))
             (screen-scale-factor (/ dpi 48))
             (image-scale-factor (* screen-scale-factor 1.5)))
        (setq org-format-latex-options
              (plist-put org-format-latex-options
                         :scale image-scale-factor))))
  )

;; Better code in latex
(use-package engrave-faces
  :config
  (setq org-latex-src-block-backend 'engraved))

(use-package apheleia
  :init (apheleia-global-mode))

(use-package avy)

(use-package diff-hl
  :init
  (global-diff-hl-mode)
  (diff-hl-dired-mode))

(use-package editorconfig
  :config
  (editorconfig-mode 1))

(use-package hl-todo
  :hook prog-mode)

(use-package flyspell
  :elpaca nil ;; Built-in
  :hook
  ((text-mode . flyspell-mode)
   (prog-mode . flyspell-prog-mode)))

(use-package flymake
  :elpaca nil ;; Built-in
  :hook prog-mode)

(use-package undo-tree
  :init (global-undo-tree-mode)
  :config
  (setq undo-tree-history-directory-alist '(("." . "~/.emacs.d/undo/"))))

(use-package treesit-auto
  :demand t
  :config
  (global-treesit-auto-mode)
  (setq treesit-auto-install 'prompt))

(use-package whisper
  :elpaca (whisper :host github :repo "natrys/whisper.el")
  :bind ("C-c r" . whisper-run)
  :config
  (setq whisper-model "small"
	whisper-use-threads (/ (num-processors) 2)))

(use-package writeroom-mode
  :bind (("C-c z" . writeroom-mode)))

(setq
 ;; Sync clipboard and kill ring
 yank-pop-change-selection t)

(use-package cape
  ;; Bind dedicated completion commands
  ;; Alternative prefix keys: C-c p, M-p, M-+, ...
  :bind (("C-c p p" . completion-at-point) ;; capf
         ("C-c p t" . complete-tag)        ;; etags
         ("C-c p d" . cape-dabbrev)        ;; or dabbrev-completion
         ("C-c p h" . cape-history)
         ("C-c p f" . cape-file)
         ("C-c p k" . cape-keyword)
         ("C-c p s" . cape-symbol)
         ("C-c p a" . cape-abbrev)
         ("C-c p i" . cape-ispell)
         ("C-c p l" . cape-line)
         ("C-c p w" . cape-dict)
         ("C-c p \\" . cape-tex)
         ("C-c p _" . cape-tex)
         ("C-c p ^" . cape-tex)
         ("C-c p &" . cape-sgml)
         ("C-c p r" . cape-rfc1345))
  :init
  ;; Add `completion-at-point-functions', used by `completion-at-point'.
  ;; (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-file)
  ;;(add-to-list 'completion-at-point-functions #'cape-history)
  (add-to-list 'completion-at-point-functions #'cape-keyword)
  (add-to-list 'completion-at-point-functions #'cape-tex)
  ;;(add-to-list 'completion-at-point-functions #'cape-sgml)
  ;;(add-to-list 'completion-at-point-functions #'cape-rfc1345)
  ;;(add-to-list 'completion-at-point-functions #'cape-abbrev)
  ;;(add-to-list 'completion-at-point-functions #'cape-ispell)
  ;;(add-to-list 'completion-at-point-functions #'cape-dict)
  ;;(add-to-list 'completion-at-point-functions #'cape-symbol)
  ;;(add-to-list 'completion-at-point-functions #'cape-line)
  )

;; Documentation on selected completion
(use-package corfu-info
  :elpaca nil
  :after corfu)
(use-package corfu-popupinfo
  :elpaca nil
  :after corfu
  :init (corfu-popupinfo-mode 1))

;; Quick selection
(use-package corfu-quick
  :elpaca nil
  :after corfu
  :bind
  (:map corfu-map
        ("M-q" . corfu-quick-complete)
        ("C-q" . corfu-quick-insert)))

;; Sort by history position
(use-package corfu-history
  :elpaca nil
  :after (corfu savehist)
  :init (corfu-history-mode)
  :config (add-to-list 'savehist-additional-variables 'corfu-history))

(use-package corfu
  :elpaca (corfu :files (:defaults "extensions/*"))
  :init
  (global-corfu-mode)
  :config
  (setq
   ;; Aggressive autocomplete
   corfu-auto t
   corfu-auto-delay 0
   corfu-auto-prefix 1
   ;; TAB cycling
   corfu-cycle t
   corfu-preselect 'first)

  ;; Use TAB for cycling, default is `corfu-complete'.
  :bind
  (:map corfu-map
        ("TAB" . corfu-next)
        ([tab] . corfu-next)
        ("S-TAB" . corfu-previous)
        ([backtab] . corfu-previous)))

(use-package marginalia
  :init
  (marginalia-mode))

(use-package orderless
  :init
  ;; Fast prefix matching for single completions <4 characters.
  ;; (defun orderless-fast-dispatch (word index total)
  ;;   (and (= index 0) (= total 1) (length< word 4)
  ;;     `(orderless-regexp . ,(concat "^" (regexp-quote word)))))

  ;; (orderless-define-completion-style orderless-fast
  ;;   (orderless-style-dispatchers '(orderless-fast-dispatch orderless-affix-dispatch))
  ;;   (orderless-matching-styles '(orderless-literal orderless-regexp)))

  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles partial-completion)))))

(use-package savehist
  :elpaca nil ;; Built-in
  :init
  (savehist-mode))

(use-package tempel
  :commands (tempel-expand tempel-complete tempel-insert)
  :init
  (add-to-list 'completion-at-point-functions #'tempel-complete))

;; Optional: Add tempel-collection.
;; The package is young and doesn't have comprehensive coverage.
(use-package tempel-collection)

(use-package vertico
  :init
  (vertico-mode)
  :config
  (setq vertico-count 18)
  (set-face-attribute 'vertico-current nil
		      :background "gainsboro"))

;; Display keybindings
(use-package which-key
  :init
  (which-key-mode)
  :config
  (setq which-key-frame-max-height 50))

(use-package consult
  :bind (;; C-c bindings (mode-specific-map)
         ("C-c M-x" . consult-mode-command)
         ("C-c h" . consult-history)
         ("C-c k" . consult-kmacro)
         ("C-c m" . consult-man)
         ("C-c i" . consult-info)
         ([remap Info-search] . consult-info)
         ;; C-x bindings (ctl-x-map)
         ("C-x M-:" . consult-complex-command)     ;; orig. repeat-complex-command
         ("C-x b" . consult-buffer)                ;; orig. switch-to-buffer
         ("C-x 4 b" . consult-buffer-other-window) ;; orig. switch-to-buffer-other-window
         ("C-x 5 b" . consult-buffer-other-frame)  ;; orig. switch-to-buffer-other-frame
         ("C-x r b" . consult-bookmark)            ;; orig. bookmark-jump
         ("C-x p b" . consult-project-buffer)      ;; orig. project-switch-to-buffer
         :map isearch-mode-map
         ("M-e" . consult-isearch-history)         ;; orig. isearch-edit-string
         ("M-s e" . consult-isearch-history)       ;; orig. isearch-edit-string
         ("M-s l" . consult-line)                  ;; needed by consult-line to detect isearch
         ("M-s L" . consult-line-multi)            ;; needed by consult-line to detect isearch
         ;; Minibuffer history
         :map minibuffer-local-map
         ("M-s" . consult-history)                 ;; orig. next-matching-history-element
         ("M-r" . consult-history)                 ;; orig. previous-matching-history-element
         :map boon-command-map
         ("p" . consult-line)
         ("D" . consult-keep-lines)
         ;; Registers are sort of more complex repeat commands
         ("Z s" . consult-register-load)
         ("Z t" . consult-register-store)
         ("Z f" . consult-register)
         :map boon-goto-map
         ("e" . consult-compile-error)
         ("l" . consult-goto-line)
         ("g" . consult-goto-line)
         ("f" . consult-flymake)
         ("o" . consult-outline)
         ("m" . consult-mark)
         ("k" . consult-global-mark)
         ("i" . consult-imenu)
         ("I" . consult-imenu-multi)
         :map boon-forward-search-map
         ("D" . consult-locate)
         ("l" . consult-line)
         ("L" . consult-line-multi)
         ("o" . consult-focus-lines)
         ("f" . consult-find)
         ("g" . consult-ripgrep)
         ("h" . consult-isearch-history))

  :init
  ;; Optionally configure the register formatting. This improves the register
  ;; preview for `consult-register', `consult-register-load',
  ;; `consult-register-store' and the Emacs built-ins.
  (setq register-preview-delay 0.5
        register-preview-function #'consult-register-format)

  ;; Optionally tweak the register preview window.
  ;; This adds thin lines, sorting and hides the mode line of the window.
  (advice-add #'register-preview :override #'consult-register-window)

  ;; Use Consult to select xref locations with preview
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref)

  :config

  ;; Optionally configure preview. The default value
  ;; is 'any, such that any key triggers the preview.
  ;; (setq consult-preview-key 'any)
  ;; (setq consult-preview-key "M-.")
  ;; (setq consult-preview-key '("S-<down>" "S-<up>"))
  ;; For some commands and buffer sources it is useful to configure the
  ;; :preview-key on a per-command basis using the `consult-customize' macro.
  (consult-customize
   consult-theme :preview-key '(:debounce 0.2 any)
   consult-ripgrep consult-git-grep consult-grep
   consult-bookmark consult-recent-file consult-xref
   consult--source-bookmark consult--source-file-register
   consult--source-recent-file consult--source-project-recent-file
   ;; :preview-key "M-."
   :preview-key '(:debounce 0.4 any))

  ;; Optionally configure the narrowing key.
  ;; Both < and C-+ work reasonably well.
  (setq consult-narrow-key "<") ;; "C-+"
  )

;; Consult users will also want the embark-consult package.
(use-package embark-consult  :ensure t
  :hook
  (embark-collect-mode . consult-preview-at-point-mode))

(use-package embark
  :bind
  (("C-." . embark-act)         ;; pick some comfortable binding
   ("C-;" . embark-dwim)        ;; good alternative: M-.
   ("C-h B" . embark-bindings)) ;; alternative for `describe-bindings'

  :init

  ;; Optionally replace the key help with a completing-read interface
  (setq prefix-help-command #'embark-prefix-help-command)

  ;; Show the Embark target at point via Eldoc.  You may adjust the Eldoc
  ;; strategy, if you want to see the documentation from multiple providers.
  (add-hook 'eldoc-documentation-functions #'embark-eldoc-first-target)
  ;; (setq eldoc-documentation-strategy #'eldoc-documentation-compose-eagerly)

  :config

  ;; Hide the mode line of the Embark live/completions buffers
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none)))))

(use-package magit
  :init (magit-wip-mode)
  :config
  (set-face-attribute 'magit-section-highlight nil
		      :background "gainsboro"))

(use-package gnuplot)

(use-package markdown-mode
  :config
  (add-hook 'markdown-mode-hook
            (lambda () (setq imenu-create-index-function
                             #'markdown-imenu-create-nested-index))))

;; Fixes the TOC behavior when there is no top-level heading
(defun dm/fix-markdown-toc (toc-orig)
  (let* ((toc (cdr toc-orig))
         (levels (-map #'car toc))
         (min-level (-min levels)))
    (-map (-lambda ((level . header))
            `(,(- level min-level) . ,header))
          toc)))

(use-package markdown-toc
  :after markdown-mode
  :commands (markdown-toc-generate-toc markdown-toc-generate-or-refresh-toc)
  :config
  (setq markdown-toc-user-toc-structure-manipulation-fn #'dm/fix-markdown-toc
        markdown-toc-indentation-space 2))

(use-package sml-mode)
(use-package sml-basis
  :commands (
             sml-basis-lookup-type
             sml-basis-lookup-value
             sml-basis-lookup-functor
             sml-basis-lookup-exception
             sml-basis-lookup-signature
             sml-basis-lookup-structure))

(use-package nix-mode
  :mode ("\\.nix\\'" . nix-mode))

(use-package devdocs
  :bind
  (("C-h D" . devdocs-lookup)))

(use-package elfeed
  :config
  (add-hook 'elfeed-search-mode-hook #'elfeed-update))

(use-package elfeed-org
  :after elfeed
  :config
  (setq rmh-elfeed-org-files (list (f-join org-directory dm/elfeed-file))))

(use-package eat)

(use-package trashed
  :bind
  (:map dm/open-map
	("t" . trashed)))

(load-theme 'modus-operandi)

(set-face-attribute 'default nil
		    :font "Fira Code")

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'text-mode-hook #'display-line-numbers-mode)
(setq display-line-numbers 'visual)

;; Clean up GUI elements
(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(tooltip-mode -1)
(setq use-dialog-box nil)

(use-package doom-modeline
  :demand t
  :config
  (setq doom-modeline-mu4e t)
  (doom-modeline-mode))
(use-package all-the-icons
  :if (display-graphic-p))

(setq custom-file "~/.emacs.d/custom.el")
(load custom-file t)
