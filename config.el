;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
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
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.


;; FONT settings
(setq doom-font (font-spec :family "Iosevka Nerd Font" :size 14))
(setq doom-variable-pitch-font (font-spec :family "Iosevka Nerd Font" :size 14))


(after! ox-latex
  (add-to-list 'org-latex-classes
               '("srcarticle"
                 "\\documentclass[11pt]{scrartcl}"
                 ("\\section{%s}" . "\\section*{%s}")
                 ("\\subsection{%s}" . "\\subsection*{%s}")
                 ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
                 ("\\paragraph{%s}" . "\\paragraph*{%s}")
                 ("\\subparagraph{%s}" . "\\subparagraph*{%s}")))

                                        ;  (setq org-latex-packages-alist
                                        ;        (append org-latex-packages-alist
                                        ;                '(("AUTO" "babel")
                                        ;                  ("" "csquotes"))))
  (add-to-list 'org-latex-packages-alist '("AUTO" "babel") t)
  (add-to-list 'org-latex-packages-alist '("" "csquotes") t)
  (add-to-list 'org-latex-packages-alist '("" "wrapfig")))

(setq org-latex-compiler "lualatex")
(setq org-latex-src-block-backend 'engraved)
(setq org-latex-engraved-options
      '(("commandchars" . "\\\\\\{\\}") ("highlightcolor" . "white!95!black!80!blue")
        ("breaklines" . "true")
        ("numbers" . "left")
        ("xleftmargin" . "2em")
        ("breaksymbol" . "\\color{white!60!black}\\tiny\\ensuremath{\\hookrightarrow}")))

(after! org
  (setq org-preview-latex-default-process 'imagemagick)
  (setq org-preview-latex-process-alist
        '((imagemagick :programs ("lualatex" "convert")
           :description "Convert LaTeX to PNG using LuaLaTeX and ImageMagick"
           :message "Compiling LaTeX fragment with LuaLaTeX..."
           :image-input-type "pdf"
           :image-output-type "png"
           :image-size-adjust (1.0 . 1.0)
           :latex-compiler ("lualatex -interaction nonstopmode -output-directory %o %f")
           :image-converter ("convert -density 300 -trim -quality 100 %f %O"))))
  ;; (setq org-latex-packages-alist
  ;;       '(("" "tikz" t)
  ;;         ("" "tikz-qtree" t)
  ;;         ("noend" "algpseudocode" t)))

  ;; (setq org-latex-preamble "\\usetikzlibrary{arrows.meta, positioning, automata, chains, scopes}")

  (setq org-format-latex-header
        (concat org-format-latex-header
                "\n\\usepackage{tikz}"
                "\n\\usetikzlibrary{arrows.meta, positioning, automata, chains, scopes}"
                "\n\\usepackage[noend]{algpseudocode}"))

  (setq! citar-bibliography '("~/Sync/bibliography/MyLibrary.bib")))
;; end after! org

(after! org
  (defun my/org-name-latest-clocktable (name)
    "Insert #+NAME: name before first table after point."
    (save-excursion
      (when (re-search-forward "^|.*" nil t)
        (beginning-of-line)
        (insert (format "#+NAME: %s\n" name)))))

  (defun my/org-auto-name-clocktable (&rest _)
    "Auto-name clocktable result using :name from BEGIN line."
    (message "Running clocktable advice")
    (save-excursion
      (goto-char (point-min))
      (when (re-search-forward "^#\\+BEGIN: clocktable.*:name \\(\\S-+\\)" nil t)
        (let ((name (match-string 1)))
          (forward-line)
          (when (re-search-forward "^|.*" nil t)
            (beginning-of-line)
            (unless (save-excursion (forward-line -1) (looking-at "^#\\+NAME:"))
              (insert (format "#+NAME: %s\n" name))))))))

  (advice-add 'org-update-dblock :after #'my/org-auto-name-clocktable))

;;; workaround for this https://github.com/emacs-jupyter/jupyter/issues/607
;;; Stand 22.04.26
(after! jupyter-org-client
  (defun my/jupyter-org-results-drawer-pre-blank-fix (element)
    "Advice to ensure the RESULTS drawer has a :pre-blank 0 property.
     This prevents 'wrong-type-argument wholenump nil' errors in newer Org versions."
    (if (and element (eq (org-element-type element) 'drawer))
        (progn
          (org-element-put-property element :pre-blank 0)
          element)
      element))
  (advice-add 'jupyter-org-results-drawer
              :filter-return
              #'my/jupyter-org-results-drawer-pre-blank-fix))

(after! ob-core
  (require 'ansi-color)

  (defun my/org-babel-ansi-colorize-results ()
    (when-let* ((result (org-babel-where-is-src-block-result))
                (end (save-excursion
                       (goto-char result)
                       (org-babel-result-end))))
      (ansi-color-apply-on-region result end)))

  (add-hook 'org-babel-after-execute-hook
            #'my/org-babel-ansi-colorize-results))

(after! citar
  (setq citar-file-open-functions '(("html" . citar-file-open-external)
                                    ("pdf" . citar-file-open-external)
                                    (t . find-file))))

(require 'ansi-color)
(defun display-ansi-colors ()
  (interactive)
  (let ((inhibit-read-only t))
    (ansi-color-apply-on-region (point-min) (point-max))))

;;; EMBARK

(after! embark
  (map! :map embark-region-map
        "S" #'org-insert-structure-template))

;;; GPTEL
(with-eval-after-load 'gptel

  (defun my/gptel-select-model (model)
    "Select MODEL on the GWDG backend."
    (interactive)
    (setq gptel-backend my/gptel-gwdg-backend
          gptel-model model)
    (message "GPTEL model: %s" model))

  (defvar my/gptel-models
    '(( "Reasoning (mistral)" . mistral-large-4-1t-a52b)
      ( "Coding (qwen3-coder)"    . qwen3-coder-next)
      ( "Science & Math (Qwen 397B)" . qwen3.5-397b-a17b)
      ( "Fast"      . deepseek-v4.1-flash-1017)
      ( "Vision"    . gemma-4-31b-it)
      ( "General (qwen-3.8)"   . qwen3.8-27b)
      ( "GLM (agents/tools)"       . glm-5.3)
      ( "DeepSeek"  . deepseek-v4-flash-0731)
      ( "EuroLLM"   . eurollm-22b-instruct-2512)
      ( "Llama"     . meta-llama-3.1-8b-instruct))
    "Convenient GPTEL model presets.")

  (defun my/gptel-pick-model ()
    "Choose a model from my presets."
    (interactive)
    (let* ((choice (completing-read
                    "GPTEL model: "
                    (mapcar #'car my/gptel-models)
                    nil t))
           (model (cdr (assoc choice my/gptel-models))))
      (my/gptel-select-model model)))

  (map! :leader
        :prefix ("o l" . "GPTEL")
        :desc "Pick model" "M" #'my/gptel-pick-model)

  (setq gptel-default-mode 'org-mode)
  (setq gptel-model 'qwen3.6-35b-a3b)
  (setq gptel-backend
        (gptel-make-openai "gwdg"
          :host "chat-ai.academiccloud.de"
          :endpoint "/v1/chat/completions"
          :stream t
          :key gptel-api-key
          :models
          '(
            ;; ============================================================
            ;; DeepSeek
            ;; ============================================================

            (deepseek-v4-flash-0731
             :description "DeepSeek V4 Flash 0731; fast reasoning, coding"
             :capabilities (tool json))

            (deepseek-v4.1-flash-1017
             :description "DeepSeek V4.1 Flash 1017; reasoning, coding"
             :capabilities (tool json media)
             :multimodal t
             :mime-types ("image/jpeg" "image/png" "image/gif" "image/webp"))


            ;; ============================================================
            ;; EuroLLM
            ;; ============================================================

            (eurollm-22b-instruct-2512
             :description "EuroLLM 22B Instruct 2512; multilingual")


            ;; ============================================================
            ;; Gemma
            ;; ============================================================

            (gemma-4-31b-it
             :description "Gemma 4 31B Instruct; vision"
             :capabilities (media tool json)
             :multimodal t
             :mime-types ("image/jpeg" "image/png" "image/gif" "image/webp"))


            ;; ============================================================
            ;; GLM
            ;; ============================================================

            (glm-5.3
             :description "GLM 5.3; reasoning, coding, agentic"
             :capabilities (tool json))

            (glm-5.3-flash
             :description "GLM 5.3 Flash; fast, coding, agentic"
             :capabilities (media tool json)
             :multimodal t
             :mime-types ("image/jpeg" "image/png" "image/gif" "image/webp"))


            ;; ============================================================
            ;; Meta
            ;; ============================================================

            (meta-llama-3.1-8b-instruct
             :description "Meta Llama 3.1 8B Instruct; lightweight")


            ;; ============================================================
            ;; Mistral
            ;; ============================================================

            (mistral-large-4-1t-a52b
             :description "Mistral Large 4 1T A52B; reasoning, coding, vision"
             :capabilities (media tool json)
             :multimodal t
             :mime-types ("image/jpeg" "image/png" "image/gif" "image/webp"))


            ;; ============================================================
            ;; Qwen
            ;; ============================================================

            (qwen3-30b-a3b-instruct-2507
             :description "Qwen 3 30B A3B Instruct 2507; reasoning"
             :capabilities (tool json))

            (qwen3-coder-next
             :description "Qwen 3 Coder Next; software engineering"
             :capabilities (tool json))

            (qwen3-omni-30b-a3b-instruct
             :description "Qwen 3 Omni 30B A3B Instruct; multimodal"
             :capabilities (media tool json)
             :multimodal t
             :mime-types ("image/jpeg" "image/png" "image/gif" "image/webp"))

            (qwen3.5-397b-a17b
             :description "Qwen 3.5 397B A17B; reasoning"
             :capabilities (tool json))

            (qwen3.6-35b-a3b
             :description "Qwen 3.6 35B A3B; reasoning, vision"
             :capabilities (media tool json)
             :multimodal t
             :mime-types ("image/jpeg" "image/png" "image/gif" "image/webp"))

            (qwen3.8-27b
             :description "Qwen 3.8 27B; reasoning, vision"
             :capabilities (media tool json)
             :multimodal t
             :mime-types ("image/jpeg" "image/png" "image/gif" "image/webp"))
            )))
  (defvar my/gptel-gwdg-backend gptel-backend
    "GWDG backend used by my GPTEL configuration.")
  )

;; taken from https://github.com/doomemacs/doomemacs/issues/581#issuecomment-434449160

(defun doom--get-modules (file)
  (unless (file-exists-p file)
    (user-error "%s does not exist" file))
  (with-temp-buffer
    (insert-file-contents file)
    (when (re-search-forward "(doom! " nil t)
      (goto-char (match-beginning 0))
      (cdr (sexp-at-point)))))

(defun doom--put-modules (tmpfile modules)
  (with-temp-file tmpfile
    (delay-mode-hooks (emacs-lisp-mode))
    (insert (replace-regexp-in-string " " "\n" (prin1-to-string modules)))
    (indent-region (point-min) (point-max))))

;;;###autoload
(defun doom/what-has-changed ()
  "Open an ediff session to compare the module list in
  ~/.emacs.d/init.example.el and ~/.doom.d/init.el."
  (interactive)
  (let ((old-modules (doom--get-modules (expand-file-name "static/init.example.el" doom-emacs-dir)))
        (new-modules (doom--get-modules (expand-file-name "init.el" doom-private-dir)))
        (example-init-el "/tmp/doom-init.example.el")
        (private-init-el "/tmp/doom-private-init.el"))
    (doom--put-modules example-init-el old-modules)
    (doom--put-modules private-init-el new-modules)
    (ediff private-init-el example-init-el)))

(add-to-list 'load-path "~/.doom.d/lisp/")
(require 'my-gptel-org)

;;; My Inline math

(defun my/org-inline-math ()
  (interactive)
  (insert "\\(  \\)")
  (backward-char 3))

(defun my/org-display-math ()
  (interactive)
  (insert "\\[  \\]")
  (backward-char 3))

(map! :map org-mode-map
      :i "C-c m" #'my/org-inline-math
      :i "C-c M" #'my/org-display-math)

(use-package! eglot-ltex-plus
  :commands (eglot-ltex-plus--server-program)
  :init
  (setq eglot-ltex-plus-server-path "/opt/homebrew/bin/ltex-ls-plus"
        eglot-ltex-plus-communication-channel 'stdio))

(defun my/ltex-toggle ()
  "Start or stop LTEX+ (via Eglot) in the current buffer."
  (interactive)
  (require 'eglot-ltex-plus)
  (if-let ((server (eglot-current-server)))
      (progn (eglot-shutdown server)
             (message "LTEX+ stopped"))
    (call-interactively #'eglot)
    (message "LTEX+ started")))

;; (add-hook 'eglot-managed-mode-hook
;;           (lambda ()
;;             (when (derived-mode-p 'org-mode)
;;               (if (eglot-managed-p)
;;                   (flyspell-mode -1)
;;                (flyspell-mode 1)))))

(map! :leader
      :desc "LTEX+ grammar check" "t L" #'my/ltex-toggle)

;; https://github.com/d12frosted/vulpea
(use-package! vulpea
  ;; load on first input after startup instead of blocking startup
  :defer t :after-call doom-first-input-hook
  :init
  ;; Vulpea derives its defaults from `org-directory'. Doom's :lang org
  ;; module sets it to ~/org/ - override here if your notes live elsewhere,
  ;; or set `vulpea-db-sync-directories' explicitly.
  ;; (setq vulpea-db-sync-directories (list "~/notes/"))
  :config
  (vulpea-db-autosync-mode +1))
