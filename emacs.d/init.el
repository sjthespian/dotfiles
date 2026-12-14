;;; init.el --- Emacs init file  -*- lexical-binding: t; -*-

;;; Commentary:
;; init file for drich
;;

;;; Code:

;; Fix .elc compile errors
(with-eval-after-load 'comp
  (setq native-comp-driver-options
        (cons "-mmacosx-version-min=26.0" native-comp-driver-options)))

;; Turn on better defaults
(require 'better-defaults)
(setq visible-bell nil)                 ; I hate visible bell

;;; Setup directory and path information
;; Make sure /usr/local/bin is at the beginning of the path
(setenv "PATH" (concat "/usr/local/bin:" (getenv "PATH"))
        (add-to-list 'exec-path "/usr/local/bin"))
(setenv "GOPATH" (concat (getenv "HOME") "/go"))
(setq home-directory (getenv "HOME"))
(setq lisp-directory (concat home-directory "/.emacs.d/lisp"))
(add-to-list 'load-path lisp-directory)

;; Custom variable settings

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(default-input-method "latin-1-prefix")
 '(load-home-init-file t t)
 '(focus-follows-mouse t)
 '(case-fold-search t)
 '(global-font-lock-mode t nil (font-lock))
 '(current-language-environment "Latin-1" t)
 '(user-mail-address "drich@employees.org" t)
 '(query-user-mail-address nil))
(custom-set-faces
 '(default ((t (:size "12pt"))) t))

;; Default window size and position
(if window-system
    (progn
      ; if height/width < .5, assume multiple monitors
      ; I want my Emacs window to be roughly 10% of the way across the
      ; second monitor
      (setq default-frame-alist
	    '((top . 100) (left . 100)
	      (width . 120) (height . 45)
	      (menu-bar-lines . 1)))
      (setq frameheight 45)
      (setq framewidth 120)
      (setcdr (assq 'height default-frame-alist) frameheight)
      (setcdr (assq 'width default-frame-alist) framewidth)
      (if (< (/ (float (display-pixel-height)) (display-pixel-width)) 0.5)
	  (progn
	    (setq frametop (- (/ (display-pixel-height) 2) (/ (* 14 frameheight) 2)))
	    (setq frameleft (- (/ (display-pixel-width) 2) (* 12 framewidth)))
	    )
	(progn
	  (setq frametop (- (/ (display-pixel-height) 2) (/ (* 14 frameheight) 2)))
	  (setq frameleft (- (display-pixel-width) (* 12 framewidth)))
	  )
	)
      (setcdr (assq 'top default-frame-alist) frametop)
      (setcdr (assq 'left default-frame-alist) frameleft)
      )
  )

;;; Use the better speedbar
(require 'speedbar)
(require 'sr-speedbar)
(with-eval-after-load "speedbar"
  (autoload 'sr-speedbar-toggle "sr-speedbar" nil t)
  (global-set-key (kbd "s-s") 'sr-speedbar-toggle)
  (setq sr-speedbar-right-side nil)
  (setq sr-speedbar-max-width 40)
  (setq sr-speedbar-width 30)
  (setq speedbar-show-unknown-files t)
  (make-face 'speedbar-face)
  (set-face-font 'speedbar-face "-*-Menlo-normal-normal-normal-*-10-*-*-*-m-0-iso10646-1")
  (setq speedbar-mode-hook '(lambda () (buffer-face-set 'speedbar-face)))
  (sr-speedbar-open)
;  (with-current-buffer sr-speedbar-buffer-name
;    (setq window-size-fixed 'width))
  )

;;; Package management
(require 'package)
;; marmalade appears to be dead
;;(add-to-list 'package-archives
;;	 '("marmalade" . "http://marmalade-repo.org/packages/") t)
(add-to-list 'package-archives
	     '("melpa" . "http://melpa.org/packages/") t)
(add-to-list 'package-archives
	     '("org" . "http://orgmode.org/elpa/") t) ; Org-mode's repository
(setq package-check-signature nil)
(package-initialize)
;; Uncomment to refresh packages cache -- slows startup
;(when (not package-archive-contents)
;  (package-refresh-contents))
;; NOTE: to upgrade packages, M-x package-refresh-contents M-X list-packages Ux

;; Install needed packages
(defun ensure-package-installed (&rest packages)
  "Assure every package is installed, ask for installation if it’s not.

PACKAGES contains the package to install if not already installed

Return a list of installed packages or nil for every skipped package."
  (mapcar
   (lambda (package)
     ;; (package-installed-p 'evil)
     (if (package-installed-p package)
         nil
       (if (y-or-n-p (format "Package %s is missing - install it? " package))
           (package-install package)
         package)))
   packages))

;; make sure to have downloaded archive description.
;; Or use package-archive-contents as suggested by Nicolas Dudebout
(or (file-exists-p package-user-dir)
    (package-refresh-contents))

(ensure-package-installed `cedet `dash `color-theme-sanityinc-solarized
			  `dockerfile-mode `better-defaults
			  `elpy
			  `exec-path-from-shell
			  `flycheck `flyspell
			  `go-mode `go-autocomplete `go-guru
			  `json-mode `magit 'transient 'forge `markdown-mode `lua-mode `yaml-mode
			  `groovy-mode `terraform-mode)

;;; Settings for various languages
;; enable flycheck everywhere
(global-flycheck-mode)

;; enable visual feedback on selections
;(setq transient-mark-mode t)

;; Make next/prev line behave logically
(setq line-move-visual nil)

;; default to better frame titles
(setq frame-title-format
      (concat  "%b - emacs@" (system-name)))

;; default to unified diffs
(setq diff-switches "-u")

;; always end a file with a newline
;(setq require-final-newline 'query)

;;; uncomment for CJK utf-8 support for non-Asian users
;; (require 'un-define)

;; Python
;; Some of this from https://realpython.com/emacs-the-best-python-editor/
(setenv "WORKON_HOME" (concat home-directory "/.virtualenvs"))
(elpy-enable)
(when (require 'flycheck nil t)
  (setq elpy-modules (delq 'elpy-module-flymake elpy-modules))
  (add-hook 'elpy-mode-hook 'flycheck-mode))
(setq elpy-rpc-python-command "python3"
      python-check-command "flake8"
      python-shell-interpreter "python3"
      elpy-rpc-timeout 10
      elpy-remove-modeline-lighter t)
;; prefer black for formatting
(add-hook 'elpy-mode-hook (lambda ()
                            (add-hook 'before-save-hook
                                      'elpy-black-fix-code nil t)))

;; Visual Basic mode settings
(autoload 'visual-basic-mode "visual-basic-mode" "Visual Basic editing mode" t)
(add-to-list 'auto-mode-alist '("\\.vbs\\'" . visual-basic-mode))

;; Javascript
(autoload 'js2-mode "js2-mode" nil t)
(add-to-list 'auto-mode-alist '("\\.js$" . js2-mode))

;; PHP mode settings
(autoload 'php-mode "php-mode" "PHP editing mode" t)
(add-to-list 'auto-mode-alist '("\\.php\\'" . php-mode))

;; Ruby
(autoload 'dash "dash" "Dash" t)
(add-hook 'ruby-mode-hook 'flycheck-mode)
;(flycheck-add-next-checker 'chef-foodcritic 'ruby-rubocop)

;; YAML
;(add-to-list 'load-path (concat lisp-directory "/yaml-mode"))
(autoload 'yaml-mode "yaml-mode" nil t)
(add-to-list 'auto-mode-alist '("\\.yml$" . yaml-mode))

;;
;; Markdown mode
;(add-to-list 'load-path (concat lisp-directory "/markdown-mode"))
(autoload 'markdown-mode "markdown-mode"
  "Major mode for editing Markdown files" t)
(add-to-list 'auto-mode-alist '("\\.text\\'" . markdown-mode))
(add-to-list 'auto-mode-alist '("\\.markdown\\'" . markdown-mode))
(add-to-list 'auto-mode-alist '("\\.md\\'" . markdown-mode))

;; Text mode
(dolist (hook '(text-mode-hook))
  (add-hook hook (lambda () (flyspell-mode 1))))
;; for Mac
(eval-after-load "flyspell"
  '(progn
     (define-key flyspell-mouse-map [down-mouse-3] #'flyspell-correct-word)
     (define-key flyspell-mouse-map [mouse-3] #'undefined)))

;; Lua mode settings
(setq lua-indent-level 2)

;; Go mode settings
(defun my-go-mode-hook ()
  ; Use goimports instead of go-fmt
  (setq gofmt-command "goimports")
  ; Call Gofmt before saving
  (add-hook 'before-save-hook 'gofmt-before-save)
  ; Customize compile command to run go build
  (if (not (string-match "go" compile-command))
      (set (make-local-variable 'compile-command)
           "go build -v && go test -v && go vet"))
  ; Godef jump key binding
  (local-set-key (kbd "M-.") 'godef-jump)
  (local-set-key (kbd "M-*") 'pop-tag-mark)
  )
(add-hook 'go-mode-hook 'my-go-mode-hook)
(defun auto-complete-for-go ()
  (auto-complete-mode 1))
(add-hook 'go-mode-hook 'auto-complete-for-go)
(with-eval-after-load 'go-mode
  (require 'go-autocomplete)
  (require 'go-guru))

;; Perl mode settings
;(autoload 'perl-mode "cperl-mode" "alternate mode for editing Perl programs" t)
(setq cperl-hairy t)
(setq auto-mode-alist (append (list (cons "\\.[pP][lL]$" 'cperl-mode))
                              auto-mode-alist))
(setq auto-mode-alist (append (list (cons "\\.cgi$" 'cperl-mode))
                              auto-mode-alist))
(setq interpreter-mode-alist (append interpreter-mode-alist
                                     '(("miniperl" . cperl-mode))))

;; Load nxhtml for jsp editing
;(load-file (concat lisp-directory "/nxhtml/autostart.el"))

;;;; magit for git
(global-set-key (kbd "C-x g") 'magit-status)
;(with-eval-after-load 'magit
;  (require 'forge)
;  ;; See https://logc.github.io/blog/2019/08/23/setting-up-magit-forge-with-github-enterprise-server/ for info on these settings
;  (push '("github.wdig.com" "github.wdig.com/api/v3"
;          forge-github-repository)
;        forge-alist)
;  )
  

;; Solarized color scheme
;(add-to-list 'load-path (concat lisp-directory "/emacs-color-theme-solarized"))
(if (>= emacs-major-version 24)
;; For emacs 24
    (load-theme 'sanityinc-solarized-light t)
;; -- end of emacs 24
;; For emacs 23
  (progn
    (add-to-list 'load-path (concat lisp-directory "/color-theme"))
    (require 'color-theme "color-theme")
    (eval-after-load "color-theme"
      '(progn
	 (color-theme-initialize)
	 (color-theme-hober)))
    (require 'color-theme-solarized)
    (color-theme-solarized-light)
    ))
;; -- end of emacs 23

;;
;; ensure we can talk to ssh agent for magit
(setq exec-path-from-shell-arguments nil)
(require 'exec-path-from-shell)
(when (memq window-system '(mac ns x))
  (exec-path-from-shell-initialize))
(exec-path-from-shell-copy-env "SSH_AGENT_PID")
(exec-path-from-shell-copy-env "SSH_AUTH_SOCK")

;;
;; Tramp setup
(setq tramp-default-method "ssh")

;; Don't start the server unless we can verify that it isn't running.
(require 'server)
(when (and (functionp 'server-running-p) (not (server-running-p)))
  (server-start))

;;; init.el ends here
