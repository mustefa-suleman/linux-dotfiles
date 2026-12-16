;;; init.el -*- lexical-binding: t ; -*-

(doom! :completion
       orderless
       vertico

       :ui
       deft
       doom
       dashboard
       doom-quit
       (emoji +unicode)
       hl-todo
       indent-guides
       ligatures
       minimap
       modeline
       ophints
       (popup +defaults)
       smooth-scroll
       treemacs
       unicode
       (vc-gutter +pretty)
       vi-tilde-fringe
       zen

       :editor
       (evil +everywhere)
       file-templates
       fold
       (format +onsave)
       snippets
       (whitespace +guess +trim)
       word-wrap

       :emacs
       (dired +dirvish)
       electric
       eww
       ibuffer
       tramp
       vc

       :term
       eshell
       vterm

       :checkers
       syntax

       :tools
       ansible
       debugger
       editorconfig
       (eval +overlay)
       lookup
       (lsp +eglot)
       magit
       pass
       pdf
       tree-sitter

       :os
       tty

       :lang
       (cc +lsp)
       common-lisp
       emacs-lisp
       lua
       markdown
       (org +dragndrop)
       sh
       yaml

       :app
       irc
       (rss +org)

       :config
       (default +bindings +smartparens))
