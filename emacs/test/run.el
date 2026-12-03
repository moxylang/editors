;;; run.el --- batch checks for moxy-mode -*- lexical-binding: t; -*-

;; emacs --batch -L emacs -l emacs/test/run.el

;;; Code:

(require 'moxy-mode)
(require 'eglot)

(defvar moxy-test-failures 0)

(defun moxy-test-check (ok what)
  "Count a failure and print WHAT unless OK."
  (unless ok
    (setq moxy-test-failures (1+ moxy-test-failures))
    (message "FAIL %s" what)))

(dolist (name '("a.mxy" "b.mxys"))
  (with-temp-buffer
    (setq buffer-file-name (expand-file-name name temporary-file-directory))
    (set-auto-mode)
    (moxy-test-check (eq major-mode 'moxy-mode) (format "%s opens in %s" name major-mode))
    (moxy-test-check (derived-mode-p 'c-mode) "moxy-mode derives from c-mode")
    (moxy-test-check (equal comment-start "// ") "comment-start")
    (moxy-test-check (= c-basic-offset 4) "c-basic-offset")
    (set-buffer-modified-p nil)))

(let ((contact (cdr (assq 'moxy-mode eglot-server-programs))))
  (moxy-test-check (functionp contact) "eglot knows moxy-mode")
  (moxy-test-check (equal (and (functionp contact) (funcall contact nil)) '("moxylsp"))
                   "eglot starts moxylsp"))

(message (if (zerop moxy-test-failures) "emacs checks passed"
           (format "%d emacs checks failed" moxy-test-failures)))
(kill-emacs (if (zerop moxy-test-failures) 0 1))

;;; run.el ends here
