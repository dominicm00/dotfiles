#!/usr/bin/env bash

guix shell emacs emacs-org -- "emacs --batch --eval \"(require 'org)\" --eval \"(org-babel-tangle-file \\\"System.org\\\")\""
