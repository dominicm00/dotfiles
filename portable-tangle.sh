#!/bin/sh

emacs -q --batch \
     --eval "(require 'org)" \
     --eval "(org-babel-do-load-languages 'org-babel-load-languages '((shell . t)))" \
     --eval "(org-babel-tangle-file \"System.org\")" \
     --eval "(org-babel-tangle-file \"Mobile.org\")"
