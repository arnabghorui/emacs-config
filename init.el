;; Don't show the splash screen
(setq inhibit-startup-message t)  ; Comment at end of line!

;; Turning on/off the different bars
(menu-bar-mode 1)  ; Leave this one on if you're a beginner!
(tool-bar-mode 1)
(scroll-bar-mode 1)

;; Display line numbers in every buffer
(global-display-line-numbers-mode 1)

;; Load the Modus tango-dark theme
;; (load-theme 'tango-dark t)

;; highlight current line
(global-hl-line-mode t)

;; blink cursor mode
(blink-cursor-mode t)

;; Enable transient mark mode
(transient-mark-mode 1)

;; Font configurations
(set-face-attribute 'default nil :font "JetBrains Mono" :height 130)

;; Make ESC quit prompts
(global-set-key (kbd "<escape>") 'keyboard-escape-quit)
;;=====================================================================
;; Initialize package sources
(require 'package)
(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("elpa" . "https://elpa.gnu.org/packages/")))
(package-initialize)
;; Only hits the network if the local package list cache is empty
(unless package-archive-contents
  (package-refresh-contents))
;; Bootstraps use-package itself if it's not installed yet
(unless (package-installed-p 'use-package)
   (package-install 'use-package))
(require 'use-package)
;; Makes :ensure t the default for every use-package block,
;; so you don't have to type it every time
(setq use-package-always-ensure t)
;;=====================================================================

(use-package doom-themes
  :config
  (load-theme 'doom-tokyo-night t))

;; --- Vertico: vertical minibuffer UI ---
(use-package vertico
  :init
  (vertico-mode)
  :config
  (require 'vertico-reverse)
  (vertico-reverse-mode))

;; --- Orderless: fuzzy/flexible matching ---
(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

;; Adds helpful annotations next to candidates (e.g. keybindings in M-x)
(use-package marginalia
  :init
  (marginalia-mode))

;; Saves and restores minibuffer history, floats recent items to the top
(use-package savehist
  :init
  (savehist-mode))

;; Prettify org-mode bullets
(use-package org-superstar
  :hook (org-mode . org-superstar-mode))
