;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets.
(setq user-full-name "Dmitry Shinkaruk"
      user-mail-address "dimashink@gmail.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom. Here
;; are the three important ones:
;;
;; + `doom-font'
;; + `doom-variable-pitch-font'
;; + `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;;
;; They all accept either a font-spec, font string ("Input Mono-12"), or xlfd
;; font string. You generally only need these two:
(setq doom-font (font-spec :family "JetBrainsMono" :size 17 :weight 'regular)
      doom-variable-pitch-font (font-spec :family "FreeSerif" :size 17)
      doom-big-font (font-spec :family "FiraCode Nerd Font Mono" :size 35))

;; Specify font for Cyrillic characters separately as default config was not applied
(set-fontset-font t 'cyrillic (font-spec :family "JetBrainsMono" :size 21 :weight 'regular))

(after! doom-theme
  (setq doom-themes-enable-bold t)
  (setq doom-themes-enable-italic t))

;; Mode-line configuration
(setq doom-modeline-height 10)
(custom-set-faces
  '(mode-line ((t (:family "JetBrainsMono NF" :size 12))))
  '(mode-line-inactive ((t (:family "JetBrainsMono NF" :size 12)))))
(setq doom-modeline-icon t)
(setq doom-modeline-major-mode-icon t)

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
;; (setq doom-theme 'doom-solarized-light)
(setq doom-theme 'doom-one)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type nil)


;; Here are some additional functions/macros that could help you configure Doom:
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

(setq-default tab-width 4)

;; Change local leader key to ","
(setq doom-localleader-key ",")
(setq doom-localleader-alt-key "M-,")

;; Switch windows with Ctrl+Space and h/j/k/l, even with Ctrl held.
;; Give the prefix priority over Evil states and buffer-local bindings.
(defvar my/window-switch-emulation-alist
  (let ((map (make-sparse-keymap)))
    (keymap-set map "C-SPC h" #'windmove-left)
    (keymap-set map "C-SPC j" #'windmove-down)
    (keymap-set map "C-SPC k" #'windmove-up)
    (keymap-set map "C-SPC l" #'windmove-right)
    (keymap-set map "C-SPC C-h" #'windmove-left)
    (keymap-set map "C-SPC C-j" #'windmove-down)
    (keymap-set map "C-SPC C-k" #'windmove-up)
    (keymap-set map "C-SPC C-l" #'windmove-right)
    (list (cons t map))))
(add-to-list 'emulation-mode-map-alists 'my/window-switch-emulation-alist)

;; orgmode configuration
;; Default directory for storing org files
(setq org-directory "~/Documents/org")
(setq org-roam-directory "~/Documents/org/roam")
(setq org-default-notes-file (concat org-directory "/notes.org"))
(setq org-agenda-files '("~/Documents/org" "~/Documents/org/roam"))
(setq org-log-into-drawer "LOGBOOK")
(setq org-agenda-show-future-repeats 'next)
(setq org-agenda-skip-scheduled-if-done 't)
(setq org-agenda-skip-deadline-if-done 't)
(after! org
  (setq org-todo-keywords
        '((sequence
           "TODO(t)"
           "IN-PROGRESS(s)"
           "IDEA(i)"
           "PROBLEM(p)"
           "WAITING(w)"
           "DELEGATED(d)"
           "POSTPONED(P)"
           "|"
           "DONE(x)"
           "CANCELED(c)"))
        org-todo-keyword-faces
        '(("IN-PROGRESS" . "orange")
          ("WAITING" . "purple")
          ("PROBLEM" . "red")
          ("CANCELED" . "grey")
          ("DELEGATED" . "pink")
          ("POSTPONED" . "#008080"))
        org-hide-emphasis-markers t
        org-startup-folded t
  )
)
(defun +org-match-formula (limit)
  "Match an Org LaTeX fragment or environment before LIMIT."
  (catch 'match
    (while (re-search-forward
            (rx (or "$" "\\(" "\\[" (seq bol (* blank) "\\begin{"))) limit t)
      (let* ((start (match-beginning 0))
             (element (save-excursion (goto-char start) (org-element-context)))
             (begin (pcase (org-element-type element)
                      ('latex-fragment (org-element-property :begin element))
                      ('latex-environment (org-element-property :post-affiliated element)))))
        (when (eq start begin)
          (let* ((value (org-element-property :value element))
                 (end (+ start (length (string-trim-right value)))))
            (goto-char start)
            (skip-chars-forward " \t")
            (set-match-data (list (point) end))
            (put-text-property (point) end 'font-lock-multiline t)
            (goto-char end)
            (throw 'match t)))))
    nil))

(defun +org-fontify-formulas ()
  (font-lock-add-keywords nil '((+org-match-formula (0 'org-latex-and-related prepend))) 'append))

(add-hook 'org-mode-hook #'+org-fontify-formulas)

(custom-set-faces!
  (list 'org-latex-and-related
        :foreground (doom-color 'fg)
        :background (doom-blend 'fg 'bg 0.12)
        :weight 'normal))
(setq org-capture-templates
      '(("t" "Todo" entry (file+headline "todo.org" "Inbox")
         "* TODO %?\n %i %a" :empty-lines 1)
        ("n" "Note" entry (file+headline "notes.org" "Notes")
         "* %?\n %i %a" :emptry-lines 1)
       )
)

;; Fix inserting last stored link when link is stored by id
(defadvice! +org--store-id-link-a (link)
  :filter-return #'org-id-store-link
  (when (and link org-store-link-plist)
    (add-to-list 'org-stored-links
                 (list (plist-get org-store-link-plist :link)
                       (plist-get org-store-link-plist :description))))
  link)


(setq projectile-project-search-path '("~/work"))

;; Make evil-search-word look for symbol rather than word boundaries
(with-eval-after-load 'evil
  (defalias #'forward-evil-word #'forward-evil-symbol)
  (setq-default evil-symbol-word-search t)
)

(map! :leader
      :prefix "c"
      :desc "Comment or uncomment lines"  ";" #'evilnc-comment-or-uncomment-lines
      :desc "Open code structure sidebar" "u" #'lsp-ui-imenu
      :desc "Restart LSP server for workspace" "R" #'lsp-restart-workspace
)

(defun my/yank-buffer-path-with-lines ()
  "Copy `~/path:LINE', or `~/path:BEG-END' when a multi-line region is active."
  (interactive)
  (let* ((file (or (buffer-file-name (buffer-base-buffer))
                   (user-error "Buffer is not visiting a file")))
         (region (use-region-p))
         (beg (if region (region-beginning) (point)))
         (end (if region (region-end) (point)))
         ;; A line-wise selection (evil `V') ends at the start of the next line.
         (end (if (and (> end beg) (save-excursion (goto-char end) (bolp)))
                  (1- end)
                end))
         (l1 (line-number-at-pos beg t))
         (l2 (line-number-at-pos end t))
         (path (concat (abbreviate-file-name file)
                       (format ":%d" l1)
                       (unless (= l1 l2) (format "-%d" l2)))))
    (kill-new path)
    (when (and (fboundp 'evil-visual-state-p) (evil-visual-state-p))
      (evil-exit-visual-state))
    (message "Copied: %s" path)))

(map! :leader
     :prefix "f"
     :desc "New file" "n" #'dired-create-empty-file ;; TODO: open this file after creation
     :desc "Yank file path:line" "L" #'my/yank-buffer-path-with-lines
)

(map! :leader
     :prefix "s"
     :desc "Copy visible link" "L" #'link-hint-copy-link
)

;; vterm starts in the current file's or dired buffer's directory, not in the
;; project root.
(defun my/vterm-here ()
  "Open vterm in the current window at `default-directory'."
  (interactive)
  (+vterm/here t))

(defun my/vterm-popup-toggle ()
  "Close the visible vterm popup, or open one at `default-directory'.
Each directory gets its own popup shell, reused on later toggles."
  (interactive)
  (if-let* ((win (seq-find (lambda (w)
                             (string-prefix-p "*doom:vterm-popup:"
                                              (buffer-name (window-buffer w))))
                           (window-list))))
      (delete-window win)
    (require 'vterm)
    (let* ((dir (expand-file-name default-directory))
           (buffer (get-buffer-create
                    (format "*doom:vterm-popup:%s*" (abbreviate-file-name dir)))))
      (with-current-buffer buffer
        (unless (eq major-mode 'vterm-mode)
          (setq default-directory dir)
          (vterm-mode)))
      (pop-to-buffer buffer)
      (set-window-dedicated-p (get-buffer-window buffer) t))))

(map! :leader
      :prefix "o"
      :desc "Dired" "d" #'dired-jump
      :desc "Start a debugger" "-" #'+debugger/start
      :desc "Toggle vterm popup" "T" #'my/vterm-popup-toggle
      :desc "Open vterm here" "t" #'my/vterm-here)

(map! :after evil-org
     :map evil-org-mode-map
     :localleader
     :desc "Insert structured template" :nv "S" #'org-insert-structure-template
     :desc "Run source code block" :nv "R" #'org-babel-execute-src-block
)

(map! :after lsp-mode
      :map lsp-mode-map
      :localleader
      :prefix "g"
      :desc "Open ref in other window" :n "g" #'xref-find-definitions-other-window
)


;; org-roam-ui configuration
(use-package! websocket
    :after org-roam)

(use-package! org-roam-ui
    :after org-roam ;; or :after org
;;         normally we'd recommend hooking orui after org-roam, but since org-roam does not have
;;         a hookable mode anymore, you're advised to pick something yourself
;;         if you don't care about startup time, use
;;  :hook (after-init . org-roam-ui-mode)
    :config
    (setq org-roam-ui-sync-theme t
          org-roam-ui-follow t
          org-roam-ui-update-on-save t
          org-roam-ui-open-on-start t))

(set-popup-rule! "^\\*doom:scratch" :width 0.5 :side 'right)

(use-package mindstream
  :init
  (let ((directory (expand-file-name "~/Documents/mindstream/")))
    (setq mindstream-path (expand-file-name "anon" directory)
          mindstream-archive-path (expand-file-name "archive" directory)
          mindstream-save-session-path (expand-file-name "saved" directory)))
  :config
  (mindstream-mode))

;; ArkTS (HarmonyOS). One-time grammar install:
;;   M-x treesit-install-language-grammar RET arkts
(use-package! arkts-ts-mode
  :load-path (lambda () (expand-file-name "lisp" doom-user-dir))
  :mode "\\.ets\\'"
  :hook (arkts-ts-mode-local-vars . lsp!))

;; ArkTS language server (@arkts/language-server, installed by
;; M-x lsp-install-server RET arkts-ls).  `sdkPath' must contain
;; ets/build-tools/ets-loader; override per project in .dir-locals.el.
(defvar my/arkts-sdk-path "~/.local/share/openharmony/sdk/12"
  "OpenHarmony SDK root used by the ArkTS language server.")
(defvar my/arkts-hms-path nil
  "HarmonyOS HMS SDK root (DevEco `hms' dir), or nil for pure OpenHarmony.")
(put 'my/arkts-sdk-path 'safe-local-variable #'stringp)
(put 'my/arkts-hms-path 'safe-local-variable #'string-or-null-p)

(after! lsp-mode
  (add-to-list 'lsp-language-id-configuration '(arkts-ts-mode . "ets"))
  (lsp-dependency 'ets-language-server
                  '(:system "ets-language-server")
                  '(:npm :package "@arkts/language-server"
                         :path "ets-language-server"))
  (lsp-register-client
   (make-lsp-client
    :new-connection (lsp-stdio-connection
                     (lambda ()
                       (list (lsp-package-path 'ets-language-server) "--stdio")))
    :activation-fn (lsp-activate-on "ets")
    :server-id 'arkts-ls
    :initialization-options
    (lambda ()
      `(:ets (:sdkPath ,(expand-file-name my/arkts-sdk-path)
              ,@(when my/arkts-hms-path
                  `(:hmsPath ,(expand-file-name my/arkts-hms-path))))))
    :download-server-fn
    (lambda (_client callback error-callback _update?)
      (lsp-package-ensure 'ets-language-server callback error-callback)))))

;; QML (:lang qt). One-time grammar install for qml-ts-mode:
;;   M-x treesit-install-language-grammar RET qmljs
;; Without the grammar, .qml files fall back to plain qml-mode.
(after! treesit
  (add-to-list 'treesit-language-source-alist
               '(qmljs "https://github.com/yuja/tree-sitter-qmljs")))
;; Arch's qt6-declarative installs the language server as `qmlls6'.
(setq lsp-qml-server-command "qmlls6")

;; Repo list honouring dir-local `magit-repository-directories'.
(defun my/magit-list-repositories ()
  (interactive)
  (let ((dirs magit-repository-directories))
    (magit-list-repositories)
    (with-current-buffer "*Magit Repositories*"
      (setq-local magit-repository-directories dirs)
      (magit-repolist-refresh))))

(map! :leader "g L" #'my/magit-list-repositories)

(defun my/magit-repolist-column-branch-dirty (_)
  (concat (or (magit-get-current-branch) (magit-rev-parse "--short" "HEAD"))
          (and (magit-anything-modified-p) "*")))

(defun my/magit-repolist-column-upstream-sync (_)
  "Commits ahead (↑) and behind (↓) the upstream, or \"=\" when in sync.
Without a configured upstream, compares with origin/<branch>.
Uses the local remote-tracking ref; it does not fetch."
  (when-let* ((upstream
               (or (magit-get-upstream-branch)
                   (when-let* ((branch (magit-get-current-branch))
                               (ref (concat "origin/" branch)))
                     (and (magit-ref-exists-p (concat "refs/remotes/" ref))
                          ref)))))
    (pcase-let ((`(,ahead ,behind) (magit-rev-diff-count "HEAD" upstream)))
      (if (= 0 ahead behind)
          "="
        (string-join (delq nil (list (and (> ahead 0) (format "↑ %d" ahead))
                                     (and (> behind 0) (format "↓ %d" behind))))
                     " ")))))

(after! magit-repos
  (setq magit-repolist-columns
        '(("Name"   25 magit-repolist-column-ident nil)
          ("Branch" 25 my/magit-repolist-column-branch-dirty nil)
          ("Sync"   10 my/magit-repolist-column-upstream-sync nil)
          ("Path"   99 magit-repolist-column-path nil))))

(defun my/codex-display-buffer-in-smart-split (buffer _alist)
  "Display BUFFER below a tall selected window or to the right of a wide one."
  (let* ((source (selected-window))
         (side (if (< (window-pixel-width source) (window-pixel-height source))
                   'below
                 'right)))
    (when-let ((window (ignore-errors (split-window source nil side))))
      (set-window-buffer window buffer)
      window)))

(defun my/codex-send-command-with-smart-split (command &rest args)
  "Apply the Codex split rule while running COMMAND with ARGS."
  (let ((display-buffer-alist
         (cons '("\\`\\*codex:.*\\*\\'"
                 (display-buffer-reuse-window my/codex-display-buffer-in-smart-split))
               display-buffer-alist)))
    (apply command args)))

(use-package! codex
  :commands (codex codex-send-command-with-context)
  :init
  (setq codex-program (expand-file-name "~/.local/bin/codex")
        codex-terminal-backend 'app-server
        codex-model "gpt-6.2-sol")
  :config
  (advice-add 'codex-send-command-with-context :around
              #'my/codex-send-command-with-smart-split))
