(add-to-list 'trusted-content (expand-file-name "~/.doom.d/"))
(add-to-list 'default-frame-alist '(undecorated . t))

(setq doom-font                (font-spec :family "GohuFont 14 Nerd Font Mono" :size 30)
      doom-big-font            (font-spec :family "GohuFont 14 Nerd Font Mono" :size 42)
      doom-serif-font          (font-spec :family "GohuFont 14 Nerd Font Mono" :size 28)
      doom-symbol-font         (font-spec :family "Symbols Nerd Font Mono"))

(setq text-scale-mode-step 1.05)

;; Fix italics
(custom-set-faces!
  '(font-lock-comment-face :slant normal)
  '(font-lock-doc-face     :slant normal)
  '(font-lock-string-face  :slant normal))

(setq doom-theme 'doom-one)

(setq display-line-numbers-type 'relative)

(setq org-directory "~/org/")

(after! org
  (setq org-capture-templates
        '(("j" "Journal" entry
           (file+olp+datetree "~/org/personal/journal.org")
           "* %U %?\n%i\n%a")
          ("t" "Todo" entry
           (file+headline "~/org/personal/todo.org" "Inbox")
           "* TODO %?\n%i\n%a")
          ("n" "Note" entry
           (file+headline "~/org/personal/notes.org" "Inbox")
           "* %?\n%i\n%a"))))

;;----------------------------------------
;; Inline images
;;----------------------------------------
(setq org-startup-with-inline-images t   ; render on file open
      org-image-actual-width '(500))     ; cap display width in px

(after! org-download
  (setq org-download-image-dir "images"    ; relative to the org file
        org-download-method 'directory     ; or 'attach for org-attach
        org-download-heading-lvl nil    ; don't nest dirs per heading
        org-download-timestamp "_%Y%m%d_%H%M%S"  ; appended to filename
        org-download-link-format "[[file:%s]]\n" ; plain file: links
        org-download-screenshot-method "grim -g \"$(slurp)\" %s"))

;; C-v pastes from the system clipboard in insert mode
(map! :i "C-v" #'clipboard-yank)

;; Remove EWW from popup rules to make it open in a full buffer
(after! eww
  (set-popup-rule! "^\\*eww\\*" :ignore t))

;; Open dirvish
(map! :leader
      :desc "Dirvish in current dir" "d" #'dirvish)

;; ---------------------------------------
;; RAINBOW MODE + ARGB SUPPORT
;; ---------------------------------------

(after! rainbow-mode
  (defun my/add-hyprland-color-support ()
    ;; rainbow-mode's own decimal rgb()/rgba()/hsl() matchers,
    ;; normally only active in html/css modes
    (font-lock-add-keywords nil rainbow-html-rgb-colors-font-lock-keywords t)
    (font-lock-add-keywords
     nil
     '(;; rgba(RRGGBBAA) — Hyprland hex style
       ("rgba(\\([A-Fa-f0-9]\\{8\\}\\))"
        (0 (rainbow-colorize-match
            (concat "#" (substring (match-string 1) 0 6)))))
       ;; rgb(RRGGBB) — Hyprland hex style
       ("rgb(\\([A-Fa-f0-9]\\{6\\}\\))"
        (0 (rainbow-colorize-match (concat "#" (match-string 1)))))
       ;; 0xAARRGGBB — ARGB hex
       ("0x\\([A-Fa-f0-9]\\{8\\}\\)"
        (0 (rainbow-colorize-match
            (concat "#" (substring (match-string 1) 2))))))))
  (add-hook 'rainbow-mode-hook #'my/add-hyprland-color-support))

(add-hook 'conf-mode-hook #'rainbow-mode)
(add-hook 'lua-mode-hook  #'rainbow-mode)

;; ---------------------------------------
;; CUSTOM EMACS + HYPRLAND FUNCTIONS
;; ---------------------------------------
(defun my-open-vterm-at-point ()
  "Open a vterm in the project root or current directory."
  (interactive)
  (let* ((default-directory
          (with-current-buffer (window-buffer (selected-window))
            (or (vc-root-dir)
                (when-let ((proj (project-current)))
                  (project-root proj))
                default-directory))))
    (vterm)))

(defun my/new-frame-with-vterm ()
  "Open a new Emacs frame with a vterm buffer."
  (interactive)
  (let ((frame (make-frame '((name . "emacs-vterm")))))
    (select-frame-set-input-focus frame)
    (vterm)))

;; Emacs Lisp
(use-package! macrostep
  :config
  (map! :localleader
        :mode emacs-lisp-mode
        "M" #'macrostep-expand))

(use-package! highlight-defined
  :hook (emacs-lisp-mode . highlight-defined-mode))

;;:------------------------
;;; Thanos/Wtype
;;:------------------------

(defun thanos/wtype-text (text)
  "Process TEXT for wtype, handling newlines properly."
  (let* ((has-final-newline (string-match-p "\n$" text))
         (lines (split-string text "\n"))
         (last-idx (1- (length lines))))
    (string-join
     (cl-loop for line in lines
              for i from 0
              collect (cond
                       ;; Last line without final newline
                       ((and (= i last-idx) (not has-final-newline))
                        (format "wtype -s 350 \"%s\""
                                (replace-regexp-in-string "\"" "\\\\\"" line)))
                       ;; Any other line
                       (t
                        (format "wtype -s 350 \"%s\" && wtype -k Return"
                                (replace-regexp-in-string "\"" "\\\\\"" line)))))
     " && ")))

(define-minor-mode thanos/type-mode
  "Minor mode for inserting text via wtype."
  :keymap `((,(kbd "C-c C-c") . ,(lambda () (interactive)
                                   (call-process-shell-command
                                    (thanos/wtype-text (buffer-string))
                                    nil 0)
                                   (delete-frame)))
            (,(kbd "C-c C-k") . ,(lambda () (interactive)
                                   (kill-buffer (current-buffer))))))

(defun thanos/type ()
  "Launch a temporary frame with a clean buffer for typing."
  (interactive)
  (let ((frame (make-frame '((name . "emacs-float")
                             (fullscreen . 0)
                             (undecorated . t)
                             (width . 70)
                             (height . 20))))
        (buf (get-buffer-create "emacs-float")))
    (select-frame-set-input-focus frame)  ;; <-- was select-frame
    (switch-to-buffer buf)
    (with-current-buffer buf
      (erase-buffer)
      (org-mode)
      (flyspell-mode)
      (thanos/type-mode)
      (setq-local header-line-format
                  (format " %s to insert text or %s to cancel."
                          (propertize "C-c C-c" 'face 'help-key-binding)
                          (propertize "C-c C-k" 'face 'help-key-binding)))
      (set-window-dedicated-p (selected-window) t))))

;; Evil settings
(setq-default evil-escape-delay 0.1)
(setq evil-move-cursor-back nil
      evil-want-fine-undo t)

;; Speed of which-key popup
(setq which-key-idle-delay 0.2)

;; Blink cursor
(blink-cursor-mode 1)

;; Performance optimizations
(setq read-process-output-max (* 4 1024 1024))
(setq native-comp-async-jobs-number 6)
(setq delete-by-moving-to-trash t)

;; Version control optimization
(setq vc-handled-backends '(Git))

;; Makes path completion more like find-file everywhere
(setq read-file-name-completion-ignore-case t
      read-buffer-completion-ignore-case t
      completion-ignore-case t)
;; Use the familiar C-x C-f interface for directory completion
(map! :map minibuffer-mode-map
      :when (modulep! :completion vertico)
      "C-x C-f" #'find-file)

(after! vertico
  ;; Tidies the path when you type ~/ or /
  (add-hook 'rfn-eshadow-update-overlay-hook #'vertico-directory-tidy)
  ;; Make vertico use a more minimal display
  (setq vertico-count 17
        vertico-cycle t
        vertico-resize t)
  ;; Enable alternative filter methods
  (setq vertico-sort-function #'vertico-sort-history-alpha)
  (define-key vertico-map (kbd "M-RET") #'vertico-exit-input)

  ;; History navigation
  (define-key vertico-map (kbd "C-r") #'consult-history)

  ;; Orderless matching: literal, regexp, initialism
  (setq orderless-matching-styles '(orderless-literal
                                    orderless-regexp
                                    orderless-initialism)))

;; Enhanced marginalia annotations
(after! marginalia
  ;; Show more details in marginalia
  (setq marginalia-max-relative-age 0
        marginalia-align 'right))

;; Embark
(map! :leader
      (:prefix ("k" . "embark")  ;; Using 'k' prefix instead of 'e' which conflicts with elfeed
       :desc "Embark act" "a" #'embark-act
       :desc "Embark dwim" "d" #'embark-dwim
       :desc "Embark collect" "c" #'embark-collect))

;; Configure consult for better previews
(after! consult
  (setq consult-preview-key "M-."
        consult-narrow-key "<"
        consult-line-numbers-widen t
        consult-async-min-input 2
        consult-async-refresh-delay 0.15
        consult-async-input-throttle 0.2
        consult-async-input-debounce 0.1)

  ;; More useful previews for different commands
  (consult-customize
   consult-theme consult-ripgrep consult-git-grep consult-grep
   consult-bookmark consult-recent-file consult-xref
   :preview-key '(:debounce 0.4 any)))

;; Enhanced directory navigation
(use-package! consult-dir
  :bind
  (("C-x C-d" . consult-dir)
   :map vertico-map
   ("C-x C-d" . consult-dir)
   ("C-x C-j" . consult-dir-jump-file)))

;; Add additional useful shortcuts
(map! :leader
      (:prefix "s"
       :desc "Command history" "h" #'consult-history
       :desc "Recent directories" "z" #'consult-dir))
(map! :leader
      (:prefix "f"
       :desc "Find file system-wide" "/" #'consult-find))

(after! writeroom-mode
  (setq writeroom-width 90
        writeroom-fringes-outside-margins nil
        writeroom-extra-line-spacing 4
        writeroom-mode-line nil
        writeroom-global-effects
        '(writeroom-set-alpha
          writeroom-set-menu-bar-lines
          writeroom-set-tool-bar-lines
          writeroom-set-vertical-scroll-bars
          writeroom-set-bottom-divider-width)
        writeroom-alpha 0.95)

  (add-hook! 'writeroom-mode-hook
    (defun my-writeroom-settings ()
      "Toggle line numbers, cursor, and hl-line with writeroom-mode."
      (if writeroom-mode
          (progn
            (display-line-numbers-mode +1)
            (setq cursor-type 'bar)
            (hl-line-mode -1))
        (display-line-numbers-mode +1)
        (setq cursor-type 'box)
        (hl-line-mode +1)
        (text-scale-set 0)))))

;; reddigg: browse Reddit in Emacs
(use-package! reddigg
  :commands (reddigg-view-main reddigg-view-sub reddigg-view-frontpage reddigg-view-comments)
  :config
  (setq reddigg-subs '(emacs linux programming)))

(use-package! beacon
  :config
  (setq beacon-color 0.5
        beacon-size 40
        beacon-blink-duration 0.3
        beacon-blink-delay 0.1
        beacon-blink-when-point-moves-vertically 10
        beacon-blink-when-window-scrolls t
        beacon-blink-when-window-changes t
        beacon-blink-when-focused t)
  (beacon-mode 1))

(after! org
  ;; All note files under ~/org, so C-c C-w can refile Inbox entries
  ;; straight into reference/ and infra/ files.
  (defun my/org-refile-files ()
    (directory-files-recursively org-directory "\\.org$"))
  (setq org-refile-targets
        '((nil :maxlevel . 3)
          (my/org-refile-files :maxlevel . 2)))
  (setq org-refile-use-outline-path 'file
        org-outline-path-complete-in-steps nil
        org-refile-allow-creating-parent-nodes 'confirm))

;;----------------------------------------
;; Window focus: M-hjkl
;;----------------------------------------

(map! :nvie "M-h" #'evil-window-left
      :nvie "M-j" #'evil-window-down
      :nvie "M-k" #'evil-window-up
      :nvie "M-l" #'evil-window-right)

;; evil-org's 'additional' theme binds these in normal+visual only
(map! :after evil-org
      :map evil-org-mode-map
      :nv "M-h" nil
      :nv "M-j" nil
      :nv "M-k" nil
      :nv "M-l" nil)

;;----------------------------------------
;; vterm: start in Emacs state
;;----------------------------------------

;; Re-apply after evil-collection's vterm setup, which forces insert state
(defadvice! +vterm-emacs-state-a (&rest _)
  :after #'evil-collection-vterm-setup
  (set-evil-initial-state! 'vterm-mode 'emacs))

;; Covers the case where evil-collection isn't handling vterm
(after! vterm
  (set-evil-initial-state! 'vterm-mode 'emacs))

(setq-default abbrev-mode t)
(setq save-abbrevs 'silently)
(setq abbrev-file-name "~/.doom.d/abbrev_defs")

(define-abbrev-table 'global-abbrev-table
  '(("teh" "the")
    ("kgp" "kubectl get pods")
    ("adrdr" "ansible-doc -l | grep")))

;; mode-specific
(define-abbrev-table 'sh-mode-abbrev-table
  '(("fjctl" "sudo systemctl")))

(use-package! nyan-mode
  :after doom-modeline
  :init
  (setq doom-modeline-buffer-encoding nil)  ;; optional, frees up space
  :config
  (setq
   nyan-bar-length 10
   nyan-minimum-window-width 0)
  (nyan-mode 1))

;; don't pull huge clipboard contents into the kill ring (Emacs 29+)
(setq save-interprogram-paste-before-kill (* 1024 1024))

;; stop persisting kill-ring across sessions
(after! savehist
  (setq savehist-additional-variables
        (delq 'kill-ring savehist-additional-variables)))

;; Tramp
(setq remote-file-name-inhibit-locks t
      tramp-use-scp-direct-remote-copying t
      remote-file-name-inhibit-auto-save-visited t)

(setq tramp-copy-size-limit (* 1024 1024) ;; 1MB
      tramp-verbose 2)

;;----------------------------------------
;; Completion
;;----------------------------------------

(after! flycheck
  (remove-hook 'flycheck-mode-hook #'+syntax-init-popups-h)
  (setq flycheck-display-errors-function #'flycheck-display-error-messages
        flycheck-display-errors-delay 0.3))

(use-package completion-preview
  :ensure nil
  :demand t
  :bind
  ( :map completion-preview-active-mode-map
         ("M-i" . completion-preview-insert-word)
         ("M-n" . completion-preview-next-candidate)
         ("M-p" . completion-preview-prev-candidate)
         ("M-<return>" . completion-preview-insert)
         ;; With TAB we effectively defer to the *Completions* buffer to
         ;; show more completion candidates at once.
         ("<tab>" . completion-preview-complete))
  :config
  (setq completion-preview-minimum-symbol-length 2)
  ;; Style the *Completions* buffer that <tab> pops up in normal buffers
  ;; (vertico handles the minibuffer, so these only apply here)
  (setq completions-format 'one-column
        completions-max-height 20)
  (with-eval-after-load 'org
    (add-to-list 'completion-preview-commands #'org-self-insert-command))
  (global-completion-preview-mode 1)
  )

(use-package! uniline
  :commands uniline-mode
  :config
  ;; Prevents vertical gaps between line-drawing characters
  (setq line-spacing nil))
