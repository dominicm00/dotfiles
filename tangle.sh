#!/usr/bin/env bash

guix shell emacs emacs-org -- emacs --batch \
     --eval "(require 'org)" \
     --eval "(org-babel-do-load-languages 'org-babel-load-languages '((shell . t)))" \
     --eval "(org-babel-tangle-file \"System.org\")"
