;;; init.el -*- lexical-binding: t; -*-

(defconst dm/dotfiles-directory "~/.dotfiles/"
  "Path to dotfiles directory.")
(defconst dm/emacs-config-org-file "~/.dotfiles/config/emacs/Emacs.org"
  "Path to literate org config for Emacs.")
(defconst dm/emacs-config-el-file "~/.emacs.d/config.el"
  "Path to tangled Emacs config file.")

(defun file-mod-time (file)
  (time-convert
   (file-attribute-modification-time
    (file-attributes file))
   'integer))

;; Install and activate Elpaca: https://github.com/progfolio/elpaca
(defvar elpaca-installer-version 0.11)
(defvar elpaca-directory (expand-file-name "elpaca/" user-emacs-directory))
(defvar elpaca-builds-directory (expand-file-name "builds/" elpaca-directory))
(defvar elpaca-repos-directory (expand-file-name "repos/" elpaca-directory))
(defvar elpaca-order '(elpaca :repo "https://github.com/progfolio/elpaca.git"
                              :ref nil :depth 1 :inherit ignore
                              :files (:defaults "elpaca-test.el" (:exclude "extensions"))
                              :build (:not elpaca--activate-package)))
(let* ((repo  (expand-file-name "elpaca/" elpaca-repos-directory))
       (build (expand-file-name "elpaca/" elpaca-builds-directory))
       (order (cdr elpaca-order))
       (default-directory repo))
  (add-to-list 'load-path (if (file-exists-p build) build repo))
  (unless (file-exists-p repo)
    (make-directory repo t)
    (when (<= emacs-major-version 28) (require 'subr-x))
    (condition-case-unless-debug err
        (if-let* ((buffer (pop-to-buffer-same-window "*elpaca-bootstrap*"))
                  ((zerop (apply #'call-process `("git" nil ,buffer t "clone"
                                                  ,@(when-let* ((depth (plist-get order :depth)))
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
    (let ((load-source-file-function nil)) (load "./elpaca-autoloads"))))
(add-hook 'after-init-hook #'elpaca-process-queues)
(elpaca `(,@elpaca-order))

;; Install use-package support
(elpaca elpaca-use-package
  ;; Enable elpaca use-package support.
  (elpaca-use-package-mode)
  ;; Assume :ensure t unless otherwise specified.
  (setq use-package-always-ensure t))

;; Org is mega-important for everything.
;; To make life easier we install & load it immediately.

;; (elpaca org (require 'org)) ;; Use ELPA org
(require 'org) ;; Use built-in org

(elpaca-wait)

;; If config is not tangled, or System.org has been updated,
;; tangle the config.
(when (or (not (file-exists-p dm/emacs-config-el-file))
          (> (file-mod-time dm/emacs-config-org-file)
             (file-mod-time dm/emacs-config-el-file)))
  (org-babel-tangle-file dm/emacs-config-org-file))

;; If config still doesn't exist, something is wrong!
(unless (file-exists-p dm/emacs-config-el-file)
  (error "Unable to find/create config file %s" dm/emacs-config-el-file))

;; Load dat conf (extension removed)
(load (substring dm/emacs-config-el-file 0 -3))
