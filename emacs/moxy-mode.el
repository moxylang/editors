;;; moxy-mode.el --- Major mode for Moxy -*- lexical-binding: t; -*-

;; Copyright (c) 2026 Wess Cope
;; Author: Wess Cope <opensource@wess.io>
;; URL: https://github.com/moxylang/editors
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1"))
;; Keywords: languages
;; SPDX-License-Identifier: MIT

;;; Commentary:

;; Moxy is a superset of C, so moxy-mode is c-mode plus Moxy's keywords,
;; `Result' / `Ok' / `Err', `Type::Variant' and `=>'.  It opens .mxy and .mxys
;; files and registers moxylsp, the Moxy language server, with eglot:
;;
;;   (add-to-list 'load-path "/path/to/editors/emacs")
;;   (require 'moxy-mode)
;;   (add-hook 'moxy-mode-hook #'eglot-ensure)
;;
;; moxylsp ships with the moxy compiler and must be on `exec-path'.

;;; Code:

(require 'cc-mode)

(defgroup moxy nil
  "Moxy, a superset of C."
  :group 'languages
  :prefix "moxy-")

(defcustom moxy-lsp-command '("moxylsp")
  "The Moxy language server and its arguments, for eglot.
moxylsp runs the compiler named by MOXY_PATH, or moxy on the PATH."
  :type '(repeat string))

(defcustom moxy-indent-offset 4
  "Indentation of Moxy code, the width `moxy fmt' uses."
  :type 'integer)

(defconst moxy-keywords
  '("match" "defer" "await" "in" "async" "parallel" "spawn" "namespace" "using"
    "impl" "interface" "actor" "fn" "dyn" "ref" "weak" "unowned" "strong" "self")
  "Moxy words that C does not have.")

(defconst moxy-types '("string" "Result" "Future" "map")
  "Types built into Moxy.")

(defconst moxy-font-lock-keywords
  `((,(regexp-opt moxy-keywords 'symbols) . font-lock-keyword-face)
    (,(regexp-opt moxy-types 'symbols) . font-lock-type-face)
    (,(regexp-opt '("Ok" "Err" "Some" "None" "null") 'symbols) . font-lock-constant-face)
    ("^\\(test\\)\\s-+\"" 1 font-lock-keyword-face)
    ("\\_<\\([A-Za-z_][A-Za-z0-9_]*\\)::" 1 font-lock-type-face)
    ("=>" . font-lock-keyword-face)
    ("@[A-Za-z_][A-Za-z0-9_]*" . font-lock-preprocessor-face))
  "Highlighting added on top of c-mode's.")

;;;###autoload
(define-derived-mode moxy-mode c-mode "Moxy"
  "Major mode for Moxy, a superset of C."
  (setq-local c-basic-offset moxy-indent-offset)
  (setq-local indent-tabs-mode nil)
  (setq-local comment-start "// ")
  (setq-local comment-end "")
  (font-lock-add-keywords nil moxy-font-lock-keywords))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.mxys?\\'" . moxy-mode))

;;;###autoload
(add-to-list 'interpreter-mode-alist '("moxy" . moxy-mode))

(defvar eglot-server-programs)

(with-eval-after-load 'eglot
  ;; a function, so a later change to `moxy-lsp-command' still applies
  (add-to-list 'eglot-server-programs
               `(moxy-mode . ,(lambda (&optional _interactive) moxy-lsp-command))))

(provide 'moxy-mode)
;;; moxy-mode.el ends here
