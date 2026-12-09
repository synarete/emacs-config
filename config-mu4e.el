;;; config-mu4e.el -- mu4e settings (gmail) -*- lexical-binding: t; -*-

(defun my-setup-buffer-margins (buf)
  "Forcefully inject margins into the live window showing BUF."
  (run-with-timer 0.05 nil
                  (lambda (b)
                    (when-let* ((win (get-buffer-window b)))
                      (set-window-margins win 2 2)))
                  buf))

(defun my-mu4e-compose-hook ()
  "Set fill column to 80 and enable auto-fill mode for email composition."
  (setq-local fill-column 80)
  (auto-fill-mode 1))

(defun my-mu4e-padding ()
  "Apply custom margins to gnus article buffer."
  (my-setup-buffer-margins (current-buffer)))

(defun my-mu4e-jump-to-inbox ()
  "Jump to the INBOX maildir."
  (interactive)
  (mu4e-search-maildir "/INBOX"))

(defun my-mu4e-start-message (&rest _)
  "Report mu server info (maildir, database, messages count)."
  (mu4e-message "Maildir %s; database %s; messages %d"
                (mu4e-root-maildir)
                (mu4e-database-path)
                (plist-get (mu4e-server-properties) :doccount)))

(use-package mu4e
  :ensure nil
  :defer t
  :commands (mu4e)

  :init
  (setq user-full-name "Shachar Sharon"
        user-mail-address "synarete@gmail.com")

  :config
  ;; Mail directory & sync execution
  ;; Sync with mbsync (isync), see ~/.mbsyncrc; mbsync encodes the UID in
  ;; file names, so moved messages must be renamed to avoid UID clashes
  (setq mu4e-get-mail-command "mbsync -a"
        mu4e-change-filenames-when-moving t
        mu4e-update-interval nil)

  ;; Sending mail via msmtp
  (setq send-mail-function 'sendmail-send-it
        sendmail-program (executable-find "msmtp")
        mail-specify-envelope-from t
        mail-envelope-from 'header)

  ;; Gmail folder mappings (mbsync 'SubFolders Verbatim' keeps '/')
  (setq mu4e-drafts-folder "/[Gmail]/Drafts"
        mu4e-sent-folder   "/[Gmail]/Sent Mail"
        mu4e-trash-folder  "/[Gmail]/Trash"
        mu4e-refile-folder "/[Gmail]/All Mail")

  ;; Gmail workflow & marking behavior
  (setq mu4e-trash-without-flag t
        mu4e-sent-messages-behavior 'delete
        mu4e-headers-leave-behavior 'apply)

  ;; Header display & thread configurations
  (setq mu4e-headers-visible-lines 30
        mu4e-search-include-related t
        mu4e-search-skip-duplicates t
        mu4e-use-fancy-chars nil
        mu4e-search-threads t
        mu4e-split-view 'horizontal)

  ;; Thread visual prefixing
  (setq mu4e-headers-thread-root-prefix        '("* " . "* ")
        mu4e-headers-thread-first-child-prefix '("\\-> " . "\\-> ")
        mu4e-headers-thread-child-prefix       '("|-> " . "|-> ")
        mu4e-headers-thread-last-child-prefix  '("\\-> " . "\\-> ")
        mu4e-headers-thread-connection-prefix  '("|   " . "|   ")
        mu4e-headers-thread-blank-prefix       '("    " . "    ")
        mu4e-headers-thread-duplicate-prefix   '("=   " . "=   "))

  ;; Composition behavior
  (setq mu4e-compose-format-flowed nil)

  ;; Report mu server info once it answers the startup ping
  (advice-add 'mu4e--pong-handler :after #'my-mu4e-start-message)

  ;; Face overrides
  (dolist (face '(mu4e-related-face
                  mu4e-replied-face
                  mu4e-forwarded-face
                  mu4e-unread-face
                  mu4e-header-face))
    (set-face-attribute face nil :slant 'normal))

  (set-face-attribute 'mu4e-thread-fold-face nil
                      :background 'unspecified :inherit 'default)
  (set-face-attribute 'mu4e-header-highlight-face nil
                      :underline nil)

  :bind
  (:map mu4e-main-mode-map
        ("i" . my-mu4e-jump-to-inbox))

  :hook
  ((mu4e-compose-mode . my-mu4e-compose-hook)
   (gnus-article-mode . my-mu4e-padding)
   (mu4e-view-mode . visual-line-mode)))
