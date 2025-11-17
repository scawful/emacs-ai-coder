;;; ai-coder-dashboard.el --- Session Manager for AI Coder -*- lexical-binding: t; -*-

;; Author: scawful
;; Version: 0.1.0
;; Package-Requires: ((emacs "27.1") (emacs-ai-coder "0.1.0"))
;; Keywords: ai, dashboard, sessions

;;; Commentary:

;; AI Coder Dashboard provides a session management interface for AI coding
;; conversations. Think of it as a mission control for your AI-assisted development.
;;
;; Features:
;; - Multiple conversation sessions
;; - Project-specific contexts (YAZE, Oracle, C++)
;; - Session history and bookmarks
;; - Quick actions and code snippets
;; - Backend switching and status

;;; Code:

(require 'emacs-ai-coder)

;;; Customization

(defgroup ai-coder-dashboard nil
  "Dashboard for AI Coder sessions."
  :group 'emacs-ai-coder
  :prefix "ai-coder-dashboard-")

(defcustom ai-coder-dashboard-buffer-name "*AI Coder Dashboard*"
  "Name of the dashboard buffer."
  :type 'string
  :group 'ai-coder-dashboard)

(defcustom ai-coder-dashboard-sessions-dir
  (expand-file-name "ai-coder-sessions" user-emacs-directory)
  "Directory to store session files."
  :type 'directory
  :group 'ai-coder-dashboard)

(defcustom ai-coder-dashboard-auto-save t
  "Automatically save sessions."
  :type 'boolean
  :group 'ai-coder-dashboard)

;;; Session Management

(defvar ai-coder-dashboard--sessions nil
  "List of active AI coder sessions.
Each session is a plist with:
  :name - Session name
  :context - Project context (yaze, oracle, cpp, general)
  :backend - AI backend (ollama, claude, etc)
  :history - Conversation history
  :created - Creation timestamp
  :modified - Last modified timestamp
  :file - Associated file/buffer
  :bookmarked - Whether session is bookmarked")

(defvar ai-coder-dashboard--current-session nil
  "Currently active session.")

(defvar ai-coder-dashboard--session-counter 0
  "Counter for auto-generated session names.")

(defun ai-coder-dashboard--generate-session-name (context)
  "Generate a session name based on CONTEXT."
  (setq ai-coder-dashboard--session-counter
        (1+ ai-coder-dashboard--session-counter))
  (format "%s-session-%d"
          (or context "general")
          ai-coder-dashboard--session-counter))

(defun ai-coder-dashboard--detect-context ()
  "Detect project context from current buffer."
  (cond
   ((string-match-p "/yaze/" (or (buffer-file-name) default-directory "")) 'yaze)
   ((string-match-p "/Oracle-of-Secrets/" (or (buffer-file-name) default-directory "")) 'oracle)
   ((and (buffer-file-name)
         (string-match-p "\\.\\(cpp\\|cc\\|h\\|hpp\\)$" (buffer-file-name))) 'cpp)
   ((and (buffer-file-name)
         (string-match-p "\\.\\(asm\\|s\\|inc\\)$" (buffer-file-name))) 'assembly)
   (t 'general)))

(defun ai-coder-dashboard--create-session (name context backend)
  "Create a new session with NAME, CONTEXT, and BACKEND."
  (let ((session (list :name name
                       :context context
                       :backend backend
                       :history nil
                       :created (current-time)
                       :modified (current-time)
                       :file (buffer-file-name)
                       :bookmarked nil)))
    (push session ai-coder-dashboard--sessions)
    session))

(defun ai-coder-dashboard--get-session (name)
  "Get session by NAME."
  (cl-find name ai-coder-dashboard--sessions
           :key (lambda (s) (plist-get s :name))
           :test #'string=))

(defun ai-coder-dashboard--delete-session (name)
  "Delete session by NAME."
  (setq ai-coder-dashboard--sessions
        (cl-remove name ai-coder-dashboard--sessions
                   :key (lambda (s) (plist-get s :name))
                   :test #'string=))
  (when (and ai-coder-dashboard--current-session
             (string= (plist-get ai-coder-dashboard--current-session :name) name))
    (setq ai-coder-dashboard--current-session nil)))

(defun ai-coder-dashboard--save-session (session)
  "Save SESSION to disk."
  (unless (file-directory-p ai-coder-dashboard-sessions-dir)
    (make-directory ai-coder-dashboard-sessions-dir t))
  (let ((file (expand-file-name
               (concat (plist-get session :name) ".el")
               ai-coder-dashboard-sessions-dir)))
    (with-temp-file file
      (prin1 session (current-buffer)))))

(defun ai-coder-dashboard--load-sessions ()
  "Load all saved sessions from disk."
  (when (file-directory-p ai-coder-dashboard-sessions-dir)
    (dolist (file (directory-files ai-coder-dashboard-sessions-dir t "\\.el$"))
      (with-temp-buffer
        (insert-file-contents file)
        (let ((session (read (current-buffer))))
          (unless (ai-coder-dashboard--get-session (plist-get session :name))
            (push session ai-coder-dashboard--sessions)))))))

;;; Dashboard Buffer

(defface ai-coder-dashboard-header
  '((t :inherit font-lock-keyword-face :weight bold :height 1.2))
  "Face for dashboard section headers."
  :group 'ai-coder-dashboard)

(defface ai-coder-dashboard-session-active
  '((t :inherit success :weight bold))
  "Face for active session."
  :group 'ai-coder-dashboard)

(defface ai-coder-dashboard-session-bookmarked
  '((t :inherit warning :weight bold))
  "Face for bookmarked sessions."
  :group 'ai-coder-dashboard)

(defface ai-coder-dashboard-context
  '((t :inherit font-lock-type-face))
  "Face for context labels."
  :group 'ai-coder-dashboard)

(defface ai-coder-dashboard-backend
  '((t :inherit font-lock-function-name-face))
  "Face for backend labels."
  :group 'ai-coder-dashboard)

(defun ai-coder-dashboard--insert-header (text)
  "Insert section header with TEXT."
  (insert (propertize text 'face 'ai-coder-dashboard-header))
  (insert "\n")
  (insert (propertize (make-string (length text) ?─) 'face 'font-lock-comment-face))
  (insert "\n"))

(defun ai-coder-dashboard--insert-session (session)
  "Insert SESSION info in dashboard."
  (let* ((name (plist-get session :name))
         (context (plist-get session :context))
         (backend (plist-get session :backend))
         (bookmarked (plist-get session :bookmarked))
         (modified (plist-get session :modified))
         (is-current (and ai-coder-dashboard--current-session
                         (string= name (plist-get ai-coder-dashboard--current-session :name))))
         (face (cond
                (is-current 'ai-coder-dashboard-session-active)
                (bookmarked 'ai-coder-dashboard-session-bookmarked)
                (t nil))))
    (insert "  ")
    (when is-current (insert "▶ "))
    (when bookmarked (insert "★ "))
    (insert-button
     name
     'action (lambda (_) (ai-coder-dashboard--switch-to-session name))
     'face face
     'follow-link t)
    (insert (format " [%s]" (propertize (format "%s" context) 'face 'ai-coder-dashboard-context)))
    (insert (format " {%s}" (propertize (format "%s" backend) 'face 'ai-coder-dashboard-backend)))
    (when modified
      (insert (format " - %s" (format-time-string "%Y-%m-%d %H:%M" modified))))
    (insert "\n")))

(defun ai-coder-dashboard--insert-quick-actions ()
  "Insert quick action buttons."
  (let ((actions '(("New Session" . ai-coder-dashboard-new-session)
                   ("Explain Code" . ai-coder-explain-code)
                   ("Fix Code" . ai-coder-fix-code)
                   ("Refactor" . ai-coder-refactor)
                   ("Generate Tests" . ai-coder-generate-tests))))
    (dolist (action actions)
      (insert "  ")
      (insert-button
       (car action)
       'action (lambda (_) (call-interactively (cdr action)))
       'face 'link
       'follow-link t)
      (insert "\n"))))

(defun ai-coder-dashboard--insert-backend-status ()
  "Insert current backend status."
  (let ((backend (or ai-coder--current-backend ai-coder-default-backend))
        (model (ai-coder--get-model (or ai-coder--current-backend ai-coder-default-backend))))
    (insert "  Backend: ")
    (insert (propertize (format "%s" backend) 'face 'ai-coder-dashboard-backend))
    (insert "\n")
    (insert "  Model: ")
    (insert (propertize (or model "not set") 'face 'font-lock-string-face))
    (insert "\n")

    ;; Ollama status
    (when (eq backend 'ollama)
      (insert "  Status: ")
      (if (ignore-errors
            (url-retrieve-synchronously
             (concat ai-coder-ollama-url "/api/tags")
             nil t 1))
          (insert (propertize "● Connected" 'face 'success))
        (insert (propertize "○ Disconnected" 'face 'error)))
      (insert "\n"))))

(defun ai-coder-dashboard--insert-context-info ()
  "Insert current context information."
  (let ((context (ai-coder-dashboard--detect-context))
        (file (buffer-file-name))
        (project (when (fboundp 'project-current)
                   (when-let ((proj (project-current)))
                     (project-root proj)))))
    (insert "  Context: ")
    (insert (propertize (format "%s" context) 'face 'ai-coder-dashboard-context))
    (insert "\n")
    (when file
      (insert "  File: ")
      (insert (propertize (file-name-nondirectory file) 'face 'font-lock-string-face))
      (insert "\n"))
    (when project
      (insert "  Project: ")
      (insert (propertize project 'face 'font-lock-comment-face))
      (insert "\n"))))

(defun ai-coder-dashboard--refresh ()
  "Refresh the dashboard buffer."
  (interactive)
  (let ((inhibit-read-only t)
        (pos (point)))
    (erase-buffer)

    ;; Title
    (insert (propertize "AI Coder Dashboard" 'face '(:height 1.5 :weight bold)))
    (insert "\n\n")

    ;; Backend Status
    (ai-coder-dashboard--insert-header "Backend Status")
    (ai-coder-dashboard--insert-backend-status)
    (insert "\n")

    ;; Current Context
    (ai-coder-dashboard--insert-header "Current Context")
    (ai-coder-dashboard--insert-context-info)
    (insert "\n")

    ;; Active Sessions
    (ai-coder-dashboard--insert-header "Sessions")
    (if ai-coder-dashboard--sessions
        (progn
          ;; Current session first
          (when ai-coder-dashboard--current-session
            (ai-coder-dashboard--insert-session ai-coder-dashboard--current-session))
          ;; Then bookmarked
          (dolist (session (cl-remove-if-not
                           (lambda (s) (and (plist-get s :bookmarked)
                                          (not (eq s ai-coder-dashboard--current-session))))
                           ai-coder-dashboard--sessions))
            (ai-coder-dashboard--insert-session session))
          ;; Then others
          (dolist (session (cl-remove-if
                           (lambda (s) (or (eq s ai-coder-dashboard--current-session)
                                         (plist-get s :bookmarked)))
                           ai-coder-dashboard--sessions))
            (ai-coder-dashboard--insert-session session)))
      (insert "  No active sessions\n"))
    (insert "\n")

    ;; Quick Actions
    (ai-coder-dashboard--insert-header "Quick Actions")
    (ai-coder-dashboard--insert-quick-actions)
    (insert "\n")

    ;; Keybindings help
    (ai-coder-dashboard--insert-header "Keybindings")
    (insert "  n - New session      s - Switch session    d - Delete session\n")
    (insert "  b - Bookmark         B - Switch backend    c - Chat\n")
    (insert "  r - Refresh          q - Quit              ? - Help\n")

    (goto-char (min pos (point-max)))))

;;; Interactive Commands

;;;###autoload
(defun ai-coder-dashboard-open ()
  "Open the AI Coder Dashboard."
  (interactive)
  (let ((buffer (get-buffer-create ai-coder-dashboard-buffer-name)))
    (with-current-buffer buffer
      (ai-coder-dashboard-mode)
      (ai-coder-dashboard--refresh))
    (pop-to-buffer buffer)))

;;;###autoload
(defun ai-coder-dashboard-new-session (name)
  "Create a new AI coder session with NAME."
  (interactive
   (list (read-string "Session name: "
                      (ai-coder-dashboard--generate-session-name
                       (ai-coder-dashboard--detect-context)))))
  (let* ((context (ai-coder-dashboard--detect-context))
         (backend (or ai-coder--current-backend ai-coder-default-backend))
         (session (ai-coder-dashboard--create-session name context backend)))
    (setq ai-coder-dashboard--current-session session)
    (when ai-coder-dashboard-auto-save
      (ai-coder-dashboard--save-session session))
    (message "Created session: %s" name)
    (when (get-buffer ai-coder-dashboard-buffer-name)
      (with-current-buffer ai-coder-dashboard-buffer-name
        (ai-coder-dashboard--refresh)))))

(defun ai-coder-dashboard--switch-to-session (name)
  "Switch to session NAME."
  (interactive
   (list (completing-read "Session: "
                          (mapcar (lambda (s) (plist-get s :name))
                                  ai-coder-dashboard--sessions)
                          nil t)))
  (let ((session (ai-coder-dashboard--get-session name)))
    (if session
        (progn
          (setq ai-coder-dashboard--current-session session)
          ;; Restore session context
          (setq ai-coder--current-backend (plist-get session :backend))
          (setq ai-coder--conversation-history (plist-get session :history))
          (message "Switched to session: %s" name)
          (when (get-buffer ai-coder-dashboard-buffer-name)
            (with-current-buffer ai-coder-dashboard-buffer-name
              (ai-coder-dashboard--refresh))))
      (message "Session not found: %s" name))))

(defun ai-coder-dashboard-delete-session (name)
  "Delete session NAME."
  (interactive
   (list (completing-read "Delete session: "
                          (mapcar (lambda (s) (plist-get s :name))
                                  ai-coder-dashboard--sessions)
                          nil t)))
  (when (yes-or-no-p (format "Delete session '%s'? " name))
    (ai-coder-dashboard--delete-session name)
    (let ((file (expand-file-name (concat name ".el")
                                   ai-coder-dashboard-sessions-dir)))
      (when (file-exists-p file)
        (delete-file file)))
    (message "Deleted session: %s" name)
    (when (get-buffer ai-coder-dashboard-buffer-name)
      (with-current-buffer ai-coder-dashboard-buffer-name
        (ai-coder-dashboard--refresh)))))

(defun ai-coder-dashboard-bookmark-session ()
  "Toggle bookmark for current session."
  (interactive)
  (when ai-coder-dashboard--current-session
    (let ((bookmarked (plist-get ai-coder-dashboard--current-session :bookmarked)))
      (plist-put ai-coder-dashboard--current-session :bookmarked (not bookmarked))
      (when ai-coder-dashboard-auto-save
        (ai-coder-dashboard--save-session ai-coder-dashboard--current-session))
      (message "Session %s %s"
               (plist-get ai-coder-dashboard--current-session :name)
               (if bookmarked "unbookmarked" "bookmarked"))
      (when (get-buffer ai-coder-dashboard-buffer-name)
        (with-current-buffer ai-coder-dashboard-buffer-name
          (ai-coder-dashboard--refresh))))))

(defun ai-coder-dashboard-save-all-sessions ()
  "Save all sessions to disk."
  (interactive)
  (dolist (session ai-coder-dashboard--sessions)
    (ai-coder-dashboard--save-session session))
  (message "Saved %d sessions" (length ai-coder-dashboard--sessions)))

(defun ai-coder-dashboard-chat-in-session ()
  "Open chat in current session."
  (interactive)
  (if ai-coder-dashboard--current-session
      (progn
        ;; Restore session state
        (setq ai-coder--current-backend
              (plist-get ai-coder-dashboard--current-session :backend))
        (setq ai-coder--conversation-history
              (plist-get ai-coder-dashboard--current-session :history))
        (ai-coder-chat))
    (message "No active session. Create one with 'n'.")))

;;; Dashboard Mode

(defvar ai-coder-dashboard-mode-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "n") #'ai-coder-dashboard-new-session)
    (define-key map (kbd "s") #'ai-coder-dashboard--switch-to-session)
    (define-key map (kbd "d") #'ai-coder-dashboard-delete-session)
    (define-key map (kbd "b") #'ai-coder-dashboard-bookmark-session)
    (define-key map (kbd "B") #'ai-coder-switch-backend)
    (define-key map (kbd "c") #'ai-coder-dashboard-chat-in-session)
    (define-key map (kbd "r") #'ai-coder-dashboard--refresh)
    (define-key map (kbd "g") #'ai-coder-dashboard--refresh)
    (define-key map (kbd "q") #'quit-window)
    (define-key map (kbd "?") #'describe-mode)
    (define-key map (kbd "RET") #'ai-coder-dashboard-chat-in-session)
    map)
  "Keymap for AI Coder Dashboard mode.")

(define-derived-mode ai-coder-dashboard-mode special-mode "AI-Dashboard"
  "Major mode for AI Coder Dashboard.

\\{ai-coder-dashboard-mode-map}"
  (setq buffer-read-only t)
  (setq truncate-lines t))

;;; Session Integration with AI Coder

(defun ai-coder-dashboard--update-session-history ()
  "Update current session with conversation history."
  (when ai-coder-dashboard--current-session
    (plist-put ai-coder-dashboard--current-session
               :history ai-coder--conversation-history)
    (plist-put ai-coder-dashboard--current-session
               :modified (current-time))
    (when ai-coder-dashboard-auto-save
      (ai-coder-dashboard--save-session ai-coder-dashboard--current-session))))

;; Hook into ai-coder to track sessions
(advice-add 'ai-coder--add-to-history :after
            (lambda (&rest _)
              (ai-coder-dashboard--update-session-history)))

;;; Initialization

;;;###autoload
(defun ai-coder-dashboard-init ()
  "Initialize AI Coder Dashboard."
  (interactive)
  (ai-coder-dashboard--load-sessions)
  (message "AI Coder Dashboard initialized with %d sessions"
           (length ai-coder-dashboard--sessions)))

(provide 'ai-coder-dashboard)

;;; ai-coder-dashboard.el ends here
