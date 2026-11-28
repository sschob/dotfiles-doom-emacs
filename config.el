;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
(let ((personal-settings "~/.doom.d/myenv.el"))
 (when (file-exists-p personal-settings)
   (load-file personal-settings))
)

;; FONT Settings

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-unicode-font' -- for unicode glyphs
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;

;; (setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 14)
;;       doom-variable-pitch-font (font-spec :family "JetBrainsMono Nerd Font" :size 14))

;; (setq doom-font (font-spec :family "Iosevka Nerd Font" :size 14)
;;      doom-variable-pitch-font (font-spec :family "Iosevka Nerd Font" :size 14))

(setq doom-font (font-spec :family "Iosevka Nerd Font Mono" :size 14)
      doom-variable-pitch-font (font-spec :family "Iosevka Aile" :size 14)
      doom-symbol-font (font-spec :family "Symbols Nerd Font Mono"))

;; INSTALL FONTS
;; brew install --cask font-iosevka-nerd-font
;; brew install --cask font-iosevka-aile                 # proportionale Variante für doom-variable-pitch-font
;; brew install --cask font-symbols-only-nerd-font       # optionaler Symbol-Fallback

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
(setq org-directory "~/org/"
      org-roam-directory "~/Sync/notes")

(setq deft-directory "~/Documents")

(setq org-cite-global-bibliography "~/Sync/bibliography/MyLibrary.bib")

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
;; (use-package! pet
;;   :config
  ;; (add-hook 'python-base-mode-hook 'pet-mode -10))

(use-package! ox-koma-letter
  :after ox)

(set-file-template! "/brief\\.org$" :trigger "__brief.org" :mode 'org-mode)


(after! org
  (setq org-latex-compiler "lualatex")
  (setq org-latex-src-block-backend 'engraved)
  (setq org-export-show-temporary-export-buffer t)
  (setq org-latex-engraved-options
        '(("commandchars" . "\\\\\\{\\}") ("highlightcolor" . "white!95!black!80!blue")
          ("breaklines" . "true")
          ("numbers" . "left")
          ("breaksymbol" . "\\color{white!60!black}\\tiny\\ensuremath{\\hookrightarrow}"))))

;; Configure ox-latex
(after! ox-latex
  (setopt org-latex-pdf-process
      '("latexmk -lualatex -interaction=nonstopmode -output-directory=%o %f"))

  (add-to-list 'org-latex-classes
               '("koma-article" "\\documentclass{scrartcl}"
                 ("\\section{%s}" . "\\section*{%s}")
                 ("\\subsection{%s}" . "\\subsection*{%s}")
                 ("\\subsubsection{%s}" . "\\subsubsection*{%s}")
                 ("\\paragraph{%s}" . "\\paragraph*{%s}")
                 ("\\subparagraph{%s}" . "\\subparagraph*{%s}")))

  (setopt org-latex-default-class "koma-article"))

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

(after! ansible
  (setq ansible-vault-password-file  "~/.ansible/vault_id.txt"))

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

;;
;; Configure GPTEL
;;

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

  (setq gptel-model 'qwen3.6-35b-a3b); 'qwen3.8-27b)
  (setq gptel-backend (gptel-get-backend "GWDG"))
  (load! "gptel-proofread"))

(use-package! mcp
  :ensure t
  :after gptel
  :custom (mcp-hub-servers
           `(
             ;; ("filesystem" . (:command "npx"
             ;;                  :args ("-y" "@modelcontextprotocol/server-filesystem")
             ;;                 :roots ("/home/lizqwer/MyProject/")))
             ("fetch" . (:command "uvx" :args ("mcp-server-fetch")))
             ;; ("arxiv-mcp-server" . (:command "uv" :args ("tool run arxiv-mcp-server")))
             ;("qdrant" . (:url "http://localhost:8000/sse"))
             ))
  :config (require 'mcp-hub)
  :hook (after-init . mcp-hub-start-all-server))

(use-package! gptel-agent
  :config (gptel-agent-update))         ;Read files from agents directories

;;
;;
;;
;; https://github.com/emacs-languagetool/eglot-ltex-plus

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

;; UV-mode https://github.com/z80dev/uv-mode
;;
;; (use-package! uv-mode
;;   :hook ((python-mode python-ts-mode) . uv-mode-auto-activate-hook))
