;;; appearance-common.el  -*- lexical-binding: t; -*-

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Common appearance settings
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Display buffer-size
(size-indication-mode)

;; Hide the tool bar
(when (fboundp 'tool-bar-mode)
  (tool-bar-mode 0))

;; Hide the menu bar
(menu-bar-mode 0)

;; Split window proportionally
(setopt window-combination-resize t)

;; Highlight matching parentheses immediately, and show the opening line
;; in the echo area when it is off-screen
(setopt show-paren-delay 0)
(setopt show-paren-context-when-visible t)

;; Faces set via the `user' theme survive any later `load-theme'
(custom-set-faces
 ;; Keep syntax highlighting in highlighted text (e.g. current line)
 '(highlight ((t (:foreground unspecified))))
 ;; Avoid italic fonts across all faces which inherit `italic'
 '(italic ((t (:slant normal))))
 ;; Plain gray cursor, regardless of theme
 '(cursor ((t (:background "gray")))))

;; Hide the scroll bar
(when (fboundp 'scroll-bar-mode)
  (scroll-bar-mode 0))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Frame and font configuration
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Private font settings
(defconst my-font-list
  '("IBM Plex Mono" "Source Code Pro" "Monospace")
  "Preferred font families, in order of preference.")

(defconst my-font-large-display-mm 400
  "Minimal physical monitor width (mm) considered a large display.")

(defun my-font-size (&optional frame)
  "Return font size for FRAME, based on its monitor's physical width."
  (let ((mm-width (car (alist-get 'mm-size
                                  (frame-monitor-attributes frame)))))
    (if (and mm-width (>= mm-width my-font-large-display-mm)) 14 12)))

(defun my-select-font (&optional frame)
  "Return the first font in `my-font-list' available for FRAME, sized."
  (let ((size (my-font-size frame)))
    (seq-some
     (lambda (family)
       (let ((name (format "%s-%d" family size)))
         (and (ignore-errors (find-font (font-spec :name name) frame))
              name)))
     my-font-list)))

(defun my-apply-font (&optional frame)
  "Set font of FRAME (default: selected) according to its monitor size."
  (let ((frame (or frame (selected-frame))))
    (when (display-graphic-p frame)
      (when-let* ((font-name (my-select-font frame)))
        (set-frame-parameter frame 'font font-name)
        (setf (alist-get 'font default-frame-alist) font-name)))))

;; Frame configuration
(use-package frame
  :ensure nil
  :custom
  ;; Prevent automatic frame resizing when graphic elements change
  (frame-inhibit-implied-resize t)

  :config
  ;; Add internal border padding inside frames
  (add-to-list 'default-frame-alist '(internal-border-width . 4))

  ;; Apply first available font, sized by monitor; also for new frames
  ;; (e.g. emacsclient frames created by a daemon)
  (my-apply-font)
  (add-hook 'after-make-frame-functions #'my-apply-font))


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; Time-display setup
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package time
  :ensure nil
  :custom
  (display-time-day-and-date t)
  (display-time-24hr-format t)
  ;; Do not display load average in mode line
  (display-time-default-load-average nil)
  :config
  (display-time-mode 1))
