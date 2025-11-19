;;; emacs-ai-coder.el --- Unified AI Coding Assistant for Emacs -*- lexical-binding: t; -*-

;; Author: scawful
;; Version: 0.1.0
;; Package-Requires: ((emacs "27.1") (request "0.3.0") (markdown-mode "2.3"))
;; Keywords: ai, coding, assistant, ollama, claude, openai
;; URL: https://github.com/scawful/emacs-ai-coder

;;; Commentary:

;; Emacs AI Coder provides a unified interface for AI coding assistants
;; supporting both cloud models (Claude, GPT, Gemini) and local models (Ollama).
;;
;; Features:
;; - Multi-backend support (Claude, OpenAI, Gemini, Ollama)
;; - Context-aware code assistance
;; - Chat interface with code context
;; - Code generation, refactoring, and debugging
;; - Project-aware operations
;; - Streaming responses
;; - Custom system prompts per project

;;; Code:

(require 'json)
(require 'url)
(require 'cl-lib)

;;; Customization

(defgroup emacs-ai-coder nil
  "AI coding assistant for Emacs."
  :group 'programming
  :prefix "ai-coder-")

(defcustom ai-coder-default-backend 'ollama
  "Default AI backend to use.
Valid values: 'ollama, 'claude, 'openai, 'gemini."
  :type '(choice (const :tag "Ollama (Local)" ollama)
                 (const :tag "Claude (Anthropic)" claude)
                 (const :tag "OpenAI (GPT)" openai)
                 (const :tag "Google Gemini" gemini))
  :group 'emacs-ai-coder)

(defcustom ai-coder-ollama-url "http://localhost:11434"
  "Ollama API endpoint."
  :type 'string
  :group 'emacs-ai-coder)

(defcustom ai-coder-ollama-model "qwen2.5-coder:latest"
  "Default Ollama model for coding tasks."
  :type 'string
  :group 'emacs-ai-coder)

(defcustom ai-coder-claude-api-key nil
  "Claude API key from Anthropic."
  :type '(choice (const :tag "Not set" nil) string)
  :group 'emacs-ai-coder)

(defcustom ai-coder-claude-model "claude-3-5-sonnet-20241022"
  "Claude model to use."
  :type 'string
  :group 'emacs-ai-coder)

(defcustom ai-coder-openai-api-key nil
  "OpenAI API key."
  :type '(choice (const :tag "Not set" nil) string)
  :group 'emacs-ai-coder)

(defcustom ai-coder-openai-model "gpt-4"
  "OpenAI model to use."
  :type 'string
  :group 'emacs-ai-coder)

(defcustom ai-coder-gemini-api-key nil
  "Google Gemini API key."
  :type '(choice (const :tag "Not set" nil) string)
  :group 'emacs-ai-coder)

(defcustom ai-coder-gemini-model "gemini-1.5-pro"
  "Gemini model to use."
  :type 'string
  :group 'emacs-ai-coder)

(defcustom ai-coder-chat-buffer-name "*AI Coder Chat*"
  "Name of the chat buffer."
  :type 'string
  :group 'emacs-ai-coder)

(defcustom ai-coder-include-project-context t
  "Include project context in requests."
  :type 'boolean
  :group 'emacs-ai-coder)

(defcustom ai-coder-max-context-lines 100
  "Maximum lines of code to include as context."
  :type 'integer
  :group 'emacs-ai-coder)

(defcustom ai-coder-system-prompt
  "You are an expert programming assistant. Provide clear, concise, and accurate code solutions. When asked to modify code, provide the complete modified version. Use markdown formatting for code blocks."
  "Default system prompt for AI."
  :type 'string
  :group 'emacs-ai-coder)

(defcustom ai-coder-project-context-files
  '(("yaze" . ("CMakeLists.txt"
               "docs/BUILD-GUIDE.md"
               "src/app/editor/editor.h"
               "src/lib/rom/rom.h"))
    ("Oracle-of-Secrets" . ("Core/symbols.asm"
                            "Docs/GEMINI.md")))
  "Alist of project names and their context files."
  :type '(alist :key-type string :value-type (repeat string))
  :group 'emacs-ai-coder)

(defun ai-coder--get-project-specific-context ()
  "Get project-specific context based on `ai-coder-project-context-files`."
  (let* ((project (project-current))
         (project-name (when project (file-name-nondirectory (directory-file-name (project-root project))))))
    (when (and project-name (assoc project-name ai-coder-project-context-files))
      (let ((context-files (cdr (assoc project-name ai-coder-project-context-files)))
            (project-root (project-root project))
            (context-str ""))
        (dolist (file context-files)
          (let ((file-path (expand-file-name file project-root)))
            (when (file-exists-p file-path)
              (with-temp-buffer
                (insert-file-contents file-path)
                (setq context-str (concat context-str
                                          (format "\n\n--- Context from %s ---\n\n" file)
                                          (buffer-string)))))))
        context-str))))


;;; State Management

(defvar ai-coder--conversation-history nil
  "Current conversation history.")

(defvar ai-coder--current-backend nil
  "Currently active backend.")

(defvar ai-coder--response-buffer nil
  "Buffer for streaming responses.")

;;; Utility Functions

(defun ai-coder--get-api-key (backend)
  "Get API key for BACKEND."
  (pcase backend
    ('claude ai-coder-claude-api-key)
    ('openai ai-coder-openai-api-key)
    ('gemini ai-coder-gemini-api-key)
    (_ nil)))

(defun ai-coder--get-model (backend)
  "Get model name for BACKEND."
  (pcase backend
    ('ollama ai-coder-ollama-model)
    ('claude ai-coder-claude-model)
    ('openai ai-coder-openai-model)
    ('gemini ai-coder-gemini-model)))

(defun ai-coder--buffer-context ()
  "Get relevant buffer context for AI."
  (let* ((start (max (point-min) (- (point) (* ai-coder-max-context-lines 80))))
         (end (min (point-max) (+ (point) (* ai-coder-max-context-lines 80))))
         (content (buffer-substring-no-properties start end))
         (file (buffer-file-name))
         (mode (symbol-name major-mode)))
    (format "File: %s\nMode: %s\nContext:\n```\n%s\n```"
            (or file "scratch")
            mode
            content)))

(defun ai-coder--project-context ()
  "Get project-level context."
  (when ai-coder-include-project-context
    (let ((project (project-current)))
      (when project
        (format "Project: %s"
                (project-root project))))))

(defun ai-coder--format-message (role content)
  "Format a message with ROLE and CONTENT."
  (list :role role :content content))

(defun ai-coder--add-to-history (role content)
  "Add message with ROLE and CONTENT to conversation history."
  (push (ai-coder--format-message role content)
        ai-coder--conversation-history))

(defun ai-coder--clear-history ()
  "Clear conversation history."
  (setq ai-coder--conversation-history nil))

;;; Backend Interface

(defun ai-coder--send-request (backend messages callback)
  "Send request to BACKEND with MESSAGES and call CALLBACK with response."
  (pcase backend
    ('claude (ai-coder--claude-request messages callback))
    ('openai (ai-coder--openai-request messages callback))
    ('gemini (ai-coder--gemini-request messages callback))
    (_ (error "Unknown backend: %s" backend))))

;;; Ollama Backend

(defun ai-coder--ollama-stream-request (messages)
  "Send a streaming request to Ollama using curl."
  (let* ((response-buffer (get-buffer-create "*AI Coder Response*"))
         (full-response "")
         (proc (make-process
                :name "ollama-stream"
                :buffer (get-buffer-create "*Ollama Stream*") ; Use a temporary buffer for raw output
                :command `("curl" "-s" "-N"
                                 ,(concat ai-coder-ollama-url "/api/chat")
                                 "-H" "Content-Type: application/json"
                                 "-d" ,(json-encode
                                        `((model . ,ai-coder-ollama-model)
                                          (messages . ,(vconcat (reverse messages)))
                                          (stream . t))))
                :sentinel (lambda (proc event)
                            (when (string-match-p "finished" event)
                              (ai-coder--add-to-history "assistant" full-response)
                              (kill-buffer (process-buffer proc))
                              (kill-process proc)))
                :filter (lambda (proc string)
                          (with-current-buffer (process-buffer proc)
                            (insert string)
                            (goto-char (point-min))
                            (let ((json-object-type 'plist))
                              (while (re-search-forward "{" nil t)
                                (let ((start (match-beginning 0)))
                                  (goto-char start)
                                  (let* ((response (json-read))
                                         (content (plist-get (plist-get response :message) :content)))
                                    (when content
                                      (setq full-response (concat full-response content))
                                      (with-current-buffer response-buffer
                                        (goto-char (point-max))
                                        (insert content)
                                        (sit-for 0))))))))))))
    (with-current-buffer response-buffer
      (erase-buffer)
      (markdown-mode))
    (pop-to-buffer response-buffer)
    proc))


;;; Claude Backend

(defun ai-coder--claude-request (messages callback)
  "Send request to Claude API with MESSAGES and call CALLBACK."
  (unless ai-coder-claude-api-key
    (error "Claude API key not set. Set ai-coder-claude-api-key"))

  (let* ((url-request-method "POST")
         (url-request-extra-headers
          `(("Content-Type" . "application/json")
            ("x-api-key" . ,ai-coder-claude-api-key)
            ("anthropic-version" . "2023-06-01")))
         (url-request-data
          (encode-coding-string
           (json-encode
            `((model . ,ai-coder-claude-model)
              (max_tokens . 4096)
              (messages . ,(vconcat (reverse messages)))))
           'utf-8)))
    (url-retrieve
     "https://api.anthropic.com/v1/messages"
     (lambda (status)
       (if (plist-get status :error)
           (message "Claude error: %s" (plist-get status :error))
         (goto-char (point-min))
         (re-search-forward "^$" nil t)
         (let* ((json-object-type 'plist)
                (json-array-type 'vector)
                (response (json-read))
                (content (plist-get (aref (plist-get response :content) 0) :text)))
           (funcall callback content))))
     nil t)))

;;; OpenAI Backend

(defun ai-coder--openai-request (messages callback)
  "Send request to OpenAI API with MESSAGES and call CALLBACK."
  (unless ai-coder-openai-api-key
    (error "OpenAI API key not set. Set ai-coder-openai-api-key"))

  (let* ((url-request-method "POST")
         (url-request-extra-headers
          `(("Content-Type" . "application/json")
            ("Authorization" . ,(concat "Bearer " ai-coder-openai-api-key))))
         (url-request-data
          (encode-coding-string
           (json-encode
            `((model . ,ai-coder-openai-model)
              (messages . ,(vconcat (reverse messages)))))
           'utf-8)))
    (url-retrieve
     "https://api.openai.com/v1/chat/completions"
     (lambda (status)
       (if (plist-get status :error)
           (message "OpenAI error: %s" (plist-get status :error))
         (goto-char (point-min))
         (re-search-forward "^$" nil t)
         (let* ((json-object-type 'plist)
                (json-array-type 'vector)
                (response (json-read))
                (content (plist-get (plist-get (aref (plist-get response :choices) 0) :message) :content)))
           (funcall callback content))))
     nil t)))

;;; Gemini Backend

(defun ai-coder--gemini-request (messages callback)
  "Send request to Gemini API with MESSAGES and call CALLBACK."
  (unless ai-coder-gemini-api-key
    (error "Gemini API key not set. Set ai-coder-gemini-api-key"))

  (let* ((url-request-method "POST")
         (url-request-extra-headers
          '(("Content-Type" . "application/json")))
         ;; Gemini uses a different message format
         (contents
          (cl-loop for msg in (reverse messages)
                   collect `((role . ,(if (equal (plist-get msg :role) "user")
                                          "user" "model"))
                            (parts . [((text . ,(plist-get msg :content)))]))))
         (url-request-data
          (encode-coding-string
           (json-encode
            `((contents . ,(vconcat contents))))
           'utf-8)))
    (url-retrieve
     (format "https://generativelanguage.googleapis.com/v1beta/models/%s:generateContent?key=%s"
             ai-coder-gemini-model
             ai-coder-gemini-api-key)
     (lambda (status)
       (if (plist-get status :error)
           (message "Gemini error: %s" (plist-get status :error))
         (goto-char (point-min))
         (re-search-forward "^$" nil t)
         (let* ((json-object-type 'plist)
                (json-array-type 'vector)
                (response (json-read))
                (candidate (aref (plist-get response :candidates) 0))
                (parts (plist-get (plist-get candidate :content) :parts))
                (first-part (aref parts 0))
                (content (plist-get first-part :text)))
           (funcall callback content))))
     nil t)))

;;; Interactive Commands

;;;###autoload
(defun ai-coder-chat ()
  "Open AI coder chat interface."
  (interactive)
  (let ((buffer (get-buffer-create ai-coder-chat-buffer-name)))
    (with-current-buffer buffer
      (unless (derived-mode-p 'ai-coder-chat-mode)
        (ai-coder-chat-mode))
      (goto-char (point-max)))
    (pop-to-buffer buffer)))

;;;###autoload
(defun ai-coder-ask (prompt)
  "Ask AI a question with PROMPT."
  (interactive "sAsk AI: ")
  (let ((backend (or ai-coder--current-backend ai-coder-default-backend))
        (context (ai-coder--buffer-context))
        (project (ai-coder--project-context))
        (project-specific-context (ai-coder--get-project-specific-context)))
    (ai-coder--add-to-history
     "user"
     (format "%s\n\n%s\n\n%s\n\nQuestion: %s"
             (or project "")
             context
             (or project-specific-context "")
             prompt))
    (message "Asking %s..." backend)
    (if (eq backend 'ollama)
        (ai-coder--ollama-stream-request
         (cons (ai-coder--format-message "system" ai-coder-system-prompt)
               ai-coder--conversation-history))
      (ai-coder--send-request
       backend
       (cons (ai-coder--format-message "system" ai-coder-system-prompt)
             ai-coder--conversation-history)
       (lambda (response)
         (ai-coder--add-to-history "assistant" response)
         (ai-coder--display-response response))))))

;;;###autoload
(defun ai-coder-explain-code ()
  "Explain the selected code or function at point."
  (interactive)
  (let ((code (if (use-region-p)
                   (buffer-substring-no-properties (region-beginning) (region-end))
                 (thing-at-point 'defun t))))
    (if code
        (ai-coder-ask (format "Explain this code:\n\n```\n%s\n```" code))
      (message "No code selected or found at point"))))

;;;###autoload
(defun ai-coder-fix-code ()
  "Ask AI to fix bugs in selected code."
  (interactive)
  (let ((code (if (use-region-p)
                   (buffer-substring-no-properties (region-beginning) (region-end))
                 (thing-at-point 'defun t))))
    (if code
        (ai-coder-ask (format "Find and fix any bugs in this code:\n\n```\n%s\n```" code))
      (message "No code selected or found at point"))))

;;;###autoload
(defun ai-coder-refactor ()
  "Ask AI to refactor selected code."
  (interactive)
  (let ((code (if (use-region-p)
                   (buffer-substring-no-properties (region-beginning) (region-end))
                 (thing-at-point 'defun t))))
    (if code
        (ai-coder-ask (format "Refactor this code to improve readability and efficiency:\n\n```\n%s\n```" code))
      (message "No code selected or found at point"))))

;;;###autoload
(defun ai-coder-generate-tests ()
  "Generate unit tests for selected code."
  (interactive)
  (let ((code (if (use-region-p)
                   (buffer-substring-no-properties (region-beginning) (region-end))
                 (thing-at-point 'defun t))))
    (if code
        (ai-coder-ask (format "Generate comprehensive unit tests for this code:\n\n```\n%s\n```" code))
      (message "No code selected or found at point"))))

;;;###autoload
(defun ai-coder-generate-docstring ()
  "Generate documentation for selected code."
  (interactive)
  (let ((code (if (use-region-p)
                   (buffer-substring-no-properties (region-beginning) (region-end))
                 (thing-at-point 'defun t))))
    (if code
        (ai-coder-ask (format "Generate detailed documentation for this code:\n\n```\n%s\n```" code))
      (message "No code selected or found at point"))))

;;;###autoload
(defun ai-coder-switch-backend (backend)
  "Switch to a different AI BACKEND."
  (interactive
   (list (intern (completing-read "Backend: "
                                  '("ollama" "claude" "openai" "gemini")
                                  nil t))))
  (setq ai-coder--current-backend backend)
  (message "Switched to %s backend" backend))

;;;###autoload
(defun ai-coder-clear-conversation ()
  "Clear the current conversation history."
  (interactive)
  (ai-coder--clear-history)
  (message "Conversation history cleared"))

(defun ai-coder--display-response (response)
  "Display AI RESPONSE in a buffer."
  (let ((buffer (get-buffer-create "*AI Coder Response*")))
    (with-current-buffer buffer
      (erase-buffer)
      (insert response)
      (markdown-mode)
      (goto-char (point-min)))
    (pop-to-buffer buffer)))

;;; Chat Mode

(defvar ai-coder-chat-mode-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "RET") #'ai-coder-chat-send)
    (define-key map (kbd "C-c C-c") #'ai-coder-chat-send)
    (define-key map (kbd "C-c C-k") #'ai-coder-clear-conversation)
    (define-key map (kbd "C-c C-b") #'ai-coder-switch-backend)
    map)
  "Keymap for AI Coder chat mode.")

(define-derived-mode ai-coder-chat-mode markdown-mode "AI-Coder-Chat"
  "Major mode for interacting with AI coding assistant."
  (setq-local header-line-format
              (format "AI Coder - Backend: %s | Model: %s"
                      (or ai-coder--current-backend ai-coder-default-backend)
                      (ai-coder--get-model (or ai-coder--current-backend
                                              ai-coder-default-backend)))))

(defun ai-coder-chat-send ()
  "Send the current message in chat buffer."
  (interactive)
  (let ((prompt (buffer-substring-no-properties (point-min) (point-max))))
    (when (string-match-p "\\S-" prompt)
      (ai-coder-ask prompt)
      (erase-buffer))))

;;; Minor Mode

;;;###autoload
(define-minor-mode ai-coder-mode
  "Minor mode for AI coding assistance."
  :lighter " AI-Coder"
  :keymap (make-sparse-keymap))

(provide 'emacs-ai-coder)

;;; emacs-ai-coder.el ends here
