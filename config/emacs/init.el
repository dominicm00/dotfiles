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

;; If config is not tangled, or System.org has been updated,
;; tangle the config.
(when (or (not (file-exists-p dm/emacs-config-el-file))
          (> (file-mod-time dm/emacs-config-org-file)
             (file-mod-time dm/emacs-config-el-file)))
  (require 'org)

  (org-babel-tangle-file dm/emacs-config-org-file))

;; If config still doesn't exist, something is wrong!
(unless (file-exists-p dm/emacs-config-el-file)
  (error "Unable to find/create config file %s" dm/emacs-config-el-file))

;; Load dat conf (extension removed)
(load (substring dm/emacs-config-el-file 0 -3))
