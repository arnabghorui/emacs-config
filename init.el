;; ============================================================
;; CORE
;; ============================================================

(setq inhibit-startup-message t)
(menu-bar-mode 1)
(tool-bar-mode -1)        ;; toolbar wastes space
(scroll-bar-mode -1)      ;; cleaner without scrollbar
(global-display-line-numbers-mode 1)
(global-hl-line-mode t)
(blink-cursor-mode t)
(transient-mark-mode 1)
;;(setq-default tab-width 2)	
(setq make-backup-files t)   ;; may change in future ~ backup files cluttering your dirs
(setq auto-save-default t)   ;; may change in future #autosave# files

;; Font
(set-face-attribute 'default nil :font "JetBrains Mono" :height 130)

;; Theme
;; (use-package doom-themes	;; tokyo-night is available via doom
;;   :config
;;   (load-theme 'doom-tokyo-night t))
(load-theme 'modus-operandi)

;; ESC to quit prompts
(global-set-key (kbd "<escape>") 'keyboard-escape-quit)


;; ============================================================
;; PACKAGE BOOTSTRAP
;; ============================================================

(require 'package)
(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("elpa"  . "https://elpa.gnu.org/packages/")))
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))
(unless (package-installed-p 'use-package)
  (package-install 'use-package))
(require 'use-package)
(setq use-package-always-ensure t)

;; ============================================================
;; MINIBUFFER — vertico + orderless
;; ============================================================

(use-package vertico
  :init (vertico-mode)
  :config
  (require 'vertico-reverse)
  (vertico-reverse-mode))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :init (marginalia-mode))

(use-package savehist
  :init (savehist-mode))

;; consult — enhanced search and navigation commands
(use-package consult
  :bind (("C-s"   . consult-line)      ;; search in buffer (replaces isearch)
         ("C-x b" . consult-buffer)    ;; better buffer switcher
         ("M-y"   . consult-yank-pop)  ;; better paste history
         ("C-c f" . consult-find)      ;; find files
         ("C-c g" . consult-grep)))    ;; grep across files


;; ============================================================
;; INLINE AUTOCOMPLETION — corfu
;; ============================================================

(use-package corfu
  :custom
  (corfu-auto t)
  (corfu-delay 0.2)
  (corfu-min-width 20)
  :init
  (global-corfu-mode))


;; ============================================================
;; SNIPPETS — yasnippet
;; ============================================================

(use-package yasnippet
  :config (yas-global-mode 1))

(use-package yasnippet-snippets
  :after yasnippet)


;; ============================================================
;; MULTIPLE CURSORS
;; ============================================================

(use-package multiple-cursors
  :bind (("C->"     . mc/mark-next-like-this)
         ("C-<"     . mc/mark-previous-like-this)
         ("C-c C-<" . mc/mark-all-like-this)))


;; ============================================================
;; LATEX — auctex + cdlatex + reftex + pdf-tools
;; ============================================================

(use-package diminish :ensure t)  ;; required by cdlatex :diminish

;; (use-package math-delimiters
;;   :vc (:url "https://github.com/oantolin/math-delimiters.git")
;;   :bind
;;   (:map toggle-map
;;         ("$" . math-delimiters-toggle))
;;   :commands
;;   math-delimiters-no-dollars
;;   math-delimiters-insert)


(use-package latex
  :ensure auctex
  :custom
  (TeX-save-query nil)                     ;; auto save before compile
  (TeX-source-correlate-mode t)            ;; sync source <-> PDF cursor
  (TeX-source-correlate-start-server t)
  (TeX-electric-sub-and-superscript t)     ;; auto braces for ^ and _
  (LaTeX-electric-left-right-brace t)      ;; auto close braces
  (TeX-engine 'xetex)                      ;; use xelatex (better font/unicode support)
                                           ;; change to 'luatex or 'pdflatex if you prefer
  :hook
  (LaTeX-mode . turn-on-cdlatex)
  (LaTeX-mode . prettify-symbols-mode)
  (LaTeX-mode . display-line-numbers-mode)
  (LaTeX-mode . (lambda () (setq fill-column 100)))
  :bind
  (:map LaTeX-mode-map
        ("$"       . math-delimiters-insert)
        ("C-="     . TeX-font)
        ("M-g M-n" . TeX-next-error)
        ("M-g M-p" . TeX-previous-error))
  :config
  ;; use pdf-tools as viewer
  (setcdr (assq 'output-pdf TeX-view-program-selection) '("PDF Tools")))

(use-package cdlatex
  :diminish
  :custom
  ;; Custom math modifiers: `B -> \mathbb, `k -> \mathfrak
  (cdlatex-math-modify-alist '((?B "\\mathbb"  nil t nil nil)
                               (?k "\\mathfrak" nil t nil nil)))
  ;; Custom symbol shortcuts
  (cdlatex-math-symbol-alist '((?+ "\\cup"  "\\oplus"  "\\bigoplus")
                               (?& "\\wedge" "\\cap")
                               (?* "\\times" "\\otimes")
                               (?o "\\omega" "\\circ"))))

;; RefTeX — label, reference and citation management
(use-package reftex
  :after latex
  :hook (LaTeX-mode . reftex-mode)
  :custom
  (reftex-plug-into-AUCTeX t)
  (reftex-ref-macro-prompt nil)
  ;; teach reftex about theorem-like environments
  (reftex-label-alist
   '(("theorem"     ?T "thm:"  "~\\ref{%s}" t ("theorem")     -3)
     ("lemma"       ?L "lem:"  "~\\ref{%s}" t ("lemma")       -3)
     ("proposition" ?P "prop:" "~\\ref{%s}" t ("proposition") -3)
     ("corollary"   ?C "cor:"  "~\\ref{%s}" t ("corollary")   -3)
     ("definition"  ?D "defn:" "~\\ref{%s}" t ("definition")  -3))))

;; pdf-tools — native PDF viewer inside Emacs
(use-package pdf-tools
  :init
  (pdf-loader-install)
  :config
  (setq TeX-view-split-style 'right)
  (add-hook 'TeX-after-compilation-finished-functions
            #'TeX-revert-document-buffer)  ;; auto refresh PDF after compile
  :hook
  (pdf-view-mode . pdf-view-themed-minor-mode)
  (pdf-view-mode . (lambda () (display-line-numbers-mode -1)))
  :bind
  (:map pdf-view-mode-map
        ("t" . pdf-view-themed-minor-mode)
        ("d" . pdf-view-midnight-minor-mode)
        ([remap scroll-up-command]   . pdf-view-scroll-up-or-next-page)
        ([remap scroll-down-command] . pdf-view-scroll-down-or-previous-page)))


;; ============================================================
;; ORG-MODE — notes / obsidian alternative
;; ============================================================

(use-package org
  :custom
  (org-directory "~/org")                        ;; where your notes live
  (org-default-notes-file "~/org/inbox.org")     ;; quick capture landing file
  (org-hide-emphasis-markers t)                  ;; hide *bold* markers, show result
  (org-startup-indented t)                       ;; indent headings visually
  (org-startup-with-latex-preview t)             ;; auto render math on open
  (org-pretty-entities t)                        ;; render \alpha as α in buffer
  ;;  (org-format-latex-options
  :config
   (plist-put org-format-latex-options :scale 1.5)
  :hook
  (org-mode . org-cdlatex-mode)                  ;; fast LaTeX input in org too
  (org-mode . visual-line-mode)                  ;; soft wrap lines
  :bind
  (("C-c a" . org-agenda)
   ("C-c c" . org-capture)
   ("C-c l" . org-store-link)))

;; pretty bullets
(use-package org-superstar
  :hook (org-mode . org-superstar-mode)
  :config
  (setq org-superstar-headline-bullets-list '("◉" "○" "✸" "✿")))

;; auto toggle LaTeX preview as cursor moves in/out
(use-package org-fragtog
  :hook (org-mode . org-fragtog-mode))

;; LaTeX packages available in org export
(with-eval-after-load 'org
  (setq org-latex-packages-alist
        '(("" "amsmath"   t)
          ("" "amssymb"   t)
          ("" "mathtools" t)
          ("" "physics"   t))))

;; quick note capture templates
(setq org-capture-templates
      '(("n" "Note"  entry (file "~/org/inbox.org")
         "* %?\n%U\n")
        ("t" "Todo"  entry (file "~/org/inbox.org")
         "* TODO %?\n%U\n")))
