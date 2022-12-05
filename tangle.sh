#!/bin/sh

guix shell --pure --container git emacs-no-x emacs-org emacs-geiser-guile -- emacs -q --batch \
     --eval "(require 'org)" \
     --eval "(require 'geiser-guile)" \
     --eval "(setq geiser-default-implementation 'guile)" \
     --eval "(org-babel-do-load-languages 'org-babel-load-languages '((shell . t)))" \
     --eval "(org-babel-tangle-file \"System.org\")"
