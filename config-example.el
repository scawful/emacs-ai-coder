;;; config-example.el --- Example configuration for emacs-ai-coder

;; Copy this to your scawful-config.el or .spacemacs

;;; Basic Setup

;; Add to load path
(add-to-list 'load-path "~/Code/emacs-ai-coder")

;; Load the package
(require 'emacs-ai-coder)
(require 'ai-coder-spacemacs) ; For Spacemacs integration

;;; Backend Configuration

;; Default backend (choose one: 'ollama, 'claude, 'openai, 'gemini)
(setq ai-coder-default-backend 'ollama)

;;; Ollama Configuration (Local Models - Recommended for Privacy)

(setq ai-coder-ollama-url "http://localhost:11434")
(setq ai-coder-ollama-model "qwen2.5-coder:latest")

;; Available models (install with: ollama pull <model>)
;; - qwen2.5-coder:latest (recommended - fast and accurate)
;; - qwen2.5-coder:32b (better quality, slower)
;; - deepseek-coder:latest (excellent code generation)
;; - codellama:latest (Meta's code model)
;; - starcoder2:latest (good for multiple languages)

;;; Cloud Models (Optional - Requires API Keys)

;; Method 1: Direct (not recommended - visible in config)
;; (setq ai-coder-claude-api-key "sk-ant-...")
;; (setq ai-coder-openai-api-key "sk-...")
;; (setq ai-coder-gemini-api-key "...")

;; Method 2: Environment variables (recommended)
(setq ai-coder-claude-api-key (getenv "ANTHROPIC_API_KEY"))
(setq ai-coder-openai-api-key (getenv "OPENAI_API_KEY"))
(setq ai-coder-gemini-api-key (getenv "GEMINI_API_KEY"))

;; Method 3: Auth-source (most secure)
;; Add to ~/.authinfo.gpg:
;; machine anthropic.com login api password sk-ant-your-key
;; machine openai.com login api password sk-your-key
;; (setq ai-coder-claude-api-key
;;       (auth-source-pick-first-password :host "anthropic.com"))

;;; Model Selection

(setq ai-coder-claude-model "claude-3-5-sonnet-20241022")
(setq ai-coder-openai-model "gpt-4")
(setq ai-coder-gemini-model "gemini-1.5-pro")

;;; System Prompts

;; Default prompt
(setq ai-coder-system-prompt
      "You are an expert programming assistant. Provide clear, concise, and accurate code solutions. Use markdown formatting for code blocks.")

;; ROM Hacking specialized prompt
;; (setq ai-coder-system-prompt
;;       "You are an expert in SNES ROM hacking, 65816 assembly, and C++23 development. You specialize in Zelda 3 ROM editing, the Asar assembler, and modern C++ with ImGui. Provide detailed explanations and well-commented code.")

;;; Context Settings

(setq ai-coder-include-project-context t)
(setq ai-coder-max-context-lines 100) ; Increase for more context

;;; Per-Project Configuration (Optional)

;; Create .dir-locals.el in project roots:

;; For YAZE project (~/ Code/yaze/.dir-locals.el):
;; ((nil . ((ai-coder-system-prompt . "You are an expert C++23 programmer working on YAZE, a ROM editor for Zelda 3. You understand ImGui, SDL2, CMake, and SNES ROM hacking.")
;;          (ai-coder-ollama-model . "qwen2.5-coder:32b"))))

;; For Oracle project (~/Code/Oracle-of-Secrets/.dir-locals.el):
;; ((nil . ((ai-coder-system-prompt . "You are an expert in 65816 assembly and SNES ROM hacking using the Asar assembler.")
;;          (ai-coder-ollama-model . "qwen2.5-coder:latest"))))

;;; UI Configuration

(setq ai-coder-chat-buffer-name "*AI Coder Chat*")

;;; Auto-enable in programming modes

(add-hook 'prog-mode-hook #'ai-coder-mode)

;; Or enable for specific modes:
;; (add-hook 'c++-mode-hook #'ai-coder-mode)
;; (add-hook 'emacs-lisp-mode-hook #'ai-coder-mode)
;; (add-hook 'python-mode-hook #'ai-coder-mode)

;;; Keybindings (automatically set up by ai-coder-spacemacs.el)

;; SPC oa  - AI Coder prefix
;; SPC oac - Chat
;; SPC oaa - Ask
;; SPC oae - Explain code
;; SPC oaf - Fix code
;; SPC oar - Refactor
;; SPC oat - Generate tests
;; SPC oad - Generate docs
;; SPC oab - Switch backend
;; SPC oak - Clear history

;;; Advanced: Custom Commands

;; Example: Create a command to generate ROM hacking code
(defun my-ai-gen-sprite-code (sprite-name)
  "Generate SNES sprite code for SPRITE-NAME."
  (interactive "sSprite name: ")
  (ai-coder-ask
   (format "Generate 65816 assembly code for a SNES sprite called '%s' that follows the Zelda 3 sprite format. Include initialization, main loop, and basic AI routines."
           sprite-name)))

;; Example: Explain compilation errors
(defun my-ai-explain-compile-error ()
  "Explain the last compilation error."
  (interactive)
  (with-current-buffer "*compilation*"
    (goto-char (point-max))
    (let ((error (buffer-substring-no-properties
                  (save-excursion
                    (re-search-backward "^" nil t)
                    (point))
                  (point))))
      (ai-coder-ask (format "Explain this compilation error and how to fix it:\n\n%s" error)))))

;;; Performance Tuning

;; Reduce context for faster responses
;; (setq ai-coder-max-context-lines 50)

;; Disable project context for speed
;; (setq ai-coder-include-project-context nil)

;;; Recommended Workflow

;; 1. Use Ollama for quick iterations (free, private, fast)
;; 2. Switch to Claude for complex refactoring (SPC oab)
;; 3. Use GPT-4 for comprehensive documentation
;; 4. Use Gemini for multi-language code generation

;;; Example Session

;; 1. Open a C++ file in YAZE project
;; 2. Select a function
;; 3. Press SPC oae to explain it
;; 4. Press SPC oar to refactor it
;; 5. Press SPC oat to generate tests
;; 6. Press SPC oac to open chat and ask questions

;;; Tips

;; - Select code before running commands for better context
;; - Use C-c C-b in chat to switch backends mid-conversation
;; - Create .dir-locals.el for project-specific prompts
;; - Use environment variables for API keys (more secure)
;; - Start with Ollama - it's free and works offline

(message "AI Coder configured successfully!")
