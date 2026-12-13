;;; appearance-packages.el -- Appearance settings -*- lexical-binding: t; -*-

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Auto-dim settings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(defun my-auto-dim-ignore-p (&optional buffer)
  "Return non-nil if BUFFER should never be dimmed."
  (with-current-buffer (or buffer (current-buffer))
    (or (minibufferp)
        (derived-mode-p '(eat-mode
                          eshell-mode
                          help-mode
                          completion-list-mode
                          messages-buffer-mode)))))

(use-package auto-dim-other-buffers
  :ensure t
  :custom-face
  (auto-dim-other-buffers      ((t (:background "#101113"))))
  (auto-dim-other-buffers-hide ((t (:foreground "#101113"
                                                :background "#101113"))))

  :init
  ;; Ignore shell/terminal modes and special buffers from dimming. Not
  ;; via `:hook', which would target a non-existent `...-functions-hook'
  ;; as the variable is unbound until the package loads.
  (add-hook 'auto-dim-other-buffers-never-dim-buffer-functions
            #'my-auto-dim-ignore-p)

  ;; Enable the global mode during idle to keep Emacs startup crisp
  (run-with-idle-timer 1 nil #'auto-dim-other-buffers-mode))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Doom mode-line
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package doom-modeline
  :ensure t
  :hook (after-init . doom-modeline-mode)
  :custom
  (doom-modeline-bar-width 0)
  (doom-modeline-buffer-file-name-style 'relative-to-project)
  (doom-modeline-icon nil)
  (doom-modeline-major-mode-icon nil)
  (doom-modeline-time-icon nil)
  (doom-modeline-time-live-icon nil)
  (doom-modeline-battery nil)
  (doom-modeline-env-version nil)
  ;; Note: `mode-line' and `mode-line-inactive' are set with the theme below
  :custom-face
  (doom-modeline ((t (:slant normal)))))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Doom Theme & Refined Faces
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package doom-themes
  :ensure t

  :init
  ;; Keep syntax clean and flat—no distracting italics or heavy bold everywhere
  (setq doom-themes-enable-bold nil
        doom-themes-enable-italic nil)

  :config
  (load-theme 'doom-opera t)

  ;; Enable subtle doom extensions
  (doom-themes-org-config)

  ;; Custom face overrides
  (custom-set-faces
   ;; Background & Highlights
   '(default ((t (:background "#131517" :foreground "#d8dad3"))))
   '(trailing-whitespace ((t (:background "#362022"))))
   '(hl-line ((t (:background "#24292b"))))
   '(region ((t (:background "#2b3a4a"))))

   ;; Flat syntax: color only keywords, types, constants, strings, comments
   ;; and function definitions; everything else uses the default foreground.
   ;; Theme face attributes merge, so clear them with `unspecified' rather
   ;; than `:inherit default' (an explicit theme :foreground would win).
   '(font-lock-function-name-face ((t (:foreground "#eceee8"))))
   '(font-lock-function-call-face
     ((t (:foreground unspecified :slant normal :inherit unspecified))))
   '(font-lock-variable-name-face ((t (:foreground unspecified))))
   '(font-lock-variable-use-face ((t (:foreground unspecified))))
   '(font-lock-property-name-face
     ((t (:foreground unspecified :weight normal))))
   '(font-lock-property-use-face ((t (:foreground unspecified))))
   '(font-lock-operator-face ((t (:foreground unspecified))))
   '(font-lock-punctuation-face ((t (:foreground unspecified))))
   '(font-lock-number-face ((t (:foreground unspecified))))
   ;; Preprocessor directives (#include, #define, #if) in a slightly
   ;; muted keyword blue; macro names (clangd semantic tokens, via
   ;; `eglot-semantic-macro') in muted clay.
   '(font-lock-preprocessor-face
     ((t (:foreground "#7f97b2" :weight normal :inherit unspecified))))
   '(font-lock-preprocessor-char-face
     ((t (:foreground "#7f97b2" :weight normal :inherit unspecified))))
   '(eglot-semantic-macro
     ((t (:foreground "#b39a8c" :weight normal :inherit unspecified))))

   ;; Line Numbers
   '(line-number ((t (:foreground "#4a4a4a"))))
   '(line-number-current-line ((t (:foreground "#879a87" :weight bold))))

   ;; Vertical Split Divider (TTY only): same as default background,
   ;; so the one-column gap between windows is invisible
   '(vertical-border ((t (:background "#131517" :foreground "#131517"))))

   ;; Mode-line Box & Contrast
   '(mode-line
     ((t (:background "#2e3440"
                      :box (:line-width (2 . 2) :color "#2e3440")
                      :slant normal))))
   '(mode-line-inactive
     ((t (:background "#1c1e20"
                      :box (:line-width (2 . 2) :color "#1c1e20")
                      :foreground "#5c6370" :slant normal))))

   ;; Parentheses
   '(show-paren-match
     ((t (:background "#3f444a" :foreground "#ffffef" :weight bold))))

   ;; Orderless matches in minibuffer completion (no background box)
   '(orderless-match-face-0 ((t (:background unspecified :weight bold))))
   '(orderless-match-face-1 ((t (:background unspecified :weight bold))))
   '(orderless-match-face-2 ((t (:background unspecified :weight bold))))
   '(orderless-match-face-3 ((t (:background unspecified :weight bold))))))
