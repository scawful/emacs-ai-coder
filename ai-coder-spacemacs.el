;;; ai-coder-spacemacs.el --- Spacemacs Integration for AI Coder -*- lexical-binding: t; -*-

;; Author: scawful
;; Version: 0.1.0

;;; Commentary:
;; Spacemacs-specific integration for emacs-ai-coder

;;; Code:

(require 'emacs-ai-coder)
(require 'ai-coder-dashboard)

;;; Keybindings Setup

(defun ai-coder-setup-spacemacs-keys ()
  "Setup Spacemacs keybindings for AI Coder."
  (when (fboundp 'spacemacs/declare-prefix)
    (spacemacs/declare-prefix "oa" "ai-coder"))

  (when (fboundp 'evil-leader/set-key)
    (evil-leader/set-key
      ;; Dashboard & Sessions
      "oaD" 'ai-coder-dashboard-open
      "oan" 'ai-coder-dashboard-new-session
      "oas" 'ai-coder-dashboard--switch-to-session

      ;; Main commands
      "oac" 'ai-coder-chat
      "oaa" 'ai-coder-ask

      ;; Code operations
      "oae" 'ai-coder-explain-code
      "oaf" 'ai-coder-fix-code
      "oar" 'ai-coder-refactor
      "oat" 'ai-coder-generate-tests
      "oad" 'ai-coder-generate-docstring

      ;; Backend management
      "oab" 'ai-coder-switch-backend
      "oak" 'ai-coder-clear-conversation

      ;; Quick actions
      "oaE" 'ai-coder-explain-error
      "oaO" 'ai-coder-optimize
      "oaC" 'ai-coder-add-comments)))

;;; Additional Commands for Spacemacs

;;;###autoload
(defun ai-coder-explain-error ()
  "Explain the error at point or in compilation buffer."
  (interactive)
  (let ((error-msg (or (get-text-property (point) 'compilation-message)
                       (thing-at-point 'line t))))
    (when error-msg
      (ai-coder-ask (format "Explain this error and suggest a fix:\n\n%s" error-msg)))))

;;;###autoload
(defun ai-coder-optimize ()
  "Suggest optimizations for selected code."
  (interactive)
  (let ((code (if (use-region-p)
                   (buffer-substring-no-properties (region-beginning) (region-end))
                 (thing-at-point 'defun t))))
    (if code
        (ai-coder-ask (format "Suggest performance optimizations for this code:\n\n```\n%s\n```" code))
      (message "No code selected or found at point"))))

;;;###autoload
(defun ai-coder-add-comments ()
  "Add detailed comments to selected code."
  (interactive)
  (let ((code (if (use-region-p)
                   (buffer-substring-no-properties (region-beginning) (region-end))
                 (thing-at-point 'defun t))))
    (if code
        (ai-coder-ask (format "Add detailed inline comments explaining this code:\n\n```\n%s\n```" code))
      (message "No code selected or found at point"))))

;;; Project-Specific Configurations

(defun ai-coder-yaze-config ()
  "Configure AI Coder for YAZE project."
  (setq-local ai-coder-system-prompt
              "You are an expert C++23 programmer working on YAZE, a ROM editor for Zelda 3. You understand ImGui, SDL2, CMake, and SNES ROM hacking. Provide modern C++ solutions with proper error handling and documentation."))

(defun ai-coder-oracle-config ()
  "Configure AI Coder for Oracle of Secrets project."
  (setq-local ai-coder-system-prompt
              "You are an expert in 65816 assembly and SNES ROM hacking. You understand the Asar assembler, memory mapping, and Zelda 3 ROM structure. Provide well-commented assembly code with explanations."))

;;; Auto-Configuration Hooks

(defun ai-coder--auto-configure ()
  "Auto-configure AI Coder based on current file."
  (cond
   ((string-match-p "/yaze/" (or (buffer-file-name) ""))
    (ai-coder-yaze-config))
   ((string-match-p "/Oracle-of-Secrets/" (or (buffer-file-name) ""))
    (ai-coder-oracle-config))))

(add-hook 'prog-mode-hook #'ai-coder--auto-configure)

;;; Which-Key Descriptions

(with-eval-after-load 'which-key
  (which-key-add-key-based-replacements
    "SPC oa"  "ai-coder"
    "SPC oaD" "dashboard"
    "SPC oan" "new-session"
    "SPC oas" "switch-session"
    "SPC oac" "chat"
    "SPC oaa" "ask"
    "SPC oae" "explain-code"
    "SPC oaf" "fix-code"
    "SPC oar" "refactor"
    "SPC oat" "generate-tests"
    "SPC oad" "generate-docs"
    "SPC oab" "switch-backend"
    "SPC oak" "clear-history"
    "SPC oaE" "explain-error"
    "SPC oaO" "optimize"
    "SPC oaC" "add-comments"))

;;; Hydra (Optional)

(when (fboundp 'defhydra)
  (defhydra hydra-ai-coder (:color blue :hint nil)
    "
^AI Coder^           ^Code Actions^        ^Sessions^          ^Backend^
^^^^^^^^-------------------------------------------------------------------------
_D_: dashboard       _e_: explain          _n_: new session    _b_: switch backend
_c_: chat            _f_: fix bugs         _s_: switch session _k_: clear history
_a_: ask             _r_: refactor         ^^                  _m_: switch model
_q_: quit            _t_: gen tests        ^^                  ^^
^^                   _d_: gen docs         ^^                  ^^
^^                   _o_: optimize         ^^                  ^^
"
    ("D" ai-coder-dashboard-open)
    ("n" ai-coder-dashboard-new-session)
    ("s" ai-coder-dashboard--switch-to-session)
    ("c" ai-coder-chat)
    ("a" ai-coder-ask)
    ("e" ai-coder-explain-code)
    ("f" ai-coder-fix-code)
    ("r" ai-coder-refactor)
    ("t" ai-coder-generate-tests)
    ("d" ai-coder-generate-docstring)
    ("o" ai-coder-optimize)
    ("b" ai-coder-switch-backend)
    ("k" ai-coder-clear-conversation)
    ("m" (lambda () (interactive)
           (setq ai-coder-ollama-model
                 (completing-read "Model: "
                                 '("qwen2.5-coder:latest"
                                   "qwen2.5-coder:32b"
                                   "deepseek-coder:latest"
                                   "codellama:latest"
                                   "starcoder2:latest")))))
    ("q" nil "quit"))

  ;; Add hydra to keybindings
  (when (fboundp 'evil-leader/set-key)
    (evil-leader/set-key "oaA" 'hydra-ai-coder/body)))

;;; Initialize

(ai-coder-setup-spacemacs-keys)

;; Initialize dashboard
(ai-coder-dashboard-init)

;; Enable minor mode in programming buffers
(add-hook 'prog-mode-hook #'ai-coder-mode)

(provide 'ai-coder-spacemacs)

;;; ai-coder-spacemacs.el ends here
