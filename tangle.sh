#!/bin/sh

emacs -q --batch \
    --eval "(require 'org)" \
    --eval "(setq org-confirm-babel-evaluate nil)" \
    --eval "(org-babel-do-load-languages 'org-babel-load-languages '((shell . t)))" \
    --eval "(org-babel-tangle-file \"System.org\")"
