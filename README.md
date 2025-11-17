# Emacs AI Coder

A unified AI coding assistant for Emacs supporting both cloud models (Claude, GPT, Gemini) and local models (Ollama).

## Features

- **Multi-Backend Support**: Switch between Ollama, Claude, OpenAI, and Gemini
- **Context-Aware**: Automatically includes buffer and project context
- **Code Operations**: Explain, fix, refactor, generate tests, add documentation
- **Interactive Chat**: Chat interface with conversation history
- **Streaming Responses**: Real-time AI responses
- **Project-Aware**: Understands your project structure
- **Customizable**: Per-project system prompts and settings

## Installation

### Prerequisites

For local models:
```bash
# Install Ollama
brew install ollama

# Pull a coding model
ollama pull qwen2.5-coder:latest
# or
ollama pull deepseek-coder:latest
```

For cloud models, you'll need API keys from:
- [Anthropic Claude](https://console.anthropic.com/)
- [OpenAI](https://platform.openai.com/)
- [Google Gemini](https://makersuite.google.com/app/apikey)

### Emacs Setup

1. Clone this repository:
```bash
cd ~/Code
git clone https://github.com/scawful/emacs-ai-coder.git
```

2. Add to your Spacemacs config (`~/.spacemacs` or `~/Code/lisp/emacs/scawful-config.el`):
```elisp
;; Add to load path
(add-to-list 'load-path "~/Code/emacs-ai-coder")

;; Load the package
(require 'emacs-ai-coder)

;; Configure API keys (optional - only for cloud models)
(setq ai-coder-claude-api-key "your-claude-api-key")
(setq ai-coder-openai-api-key "your-openai-api-key")
(setq ai-coder-gemini-api-key "your-gemini-api-key")

;; Set default backend (optional)
(setq ai-coder-default-backend 'ollama) ; or 'claude, 'openai, 'gemini

;; Enable globally or per-mode
(add-hook 'prog-mode-hook #'ai-coder-mode)
```

## Usage

### Quick Start

```elisp
;; Open chat interface
M-x ai-coder-chat

;; Ask a question about current code
M-x ai-coder-ask

;; Explain selected code
M-x ai-coder-explain-code

;; Fix bugs in selected code
M-x ai-coder-fix-code

;; Refactor selected code
M-x ai-coder-refactor

;; Generate unit tests
M-x ai-coder-generate-tests

;; Generate documentation
M-x ai-coder-generate-docstring

;; Switch backend
M-x ai-coder-switch-backend

;; Clear conversation history
M-x ai-coder-clear-conversation
```

### Keybindings (Spacemacs Integration)

Add to your config:
```elisp
(spacemacs/declare-prefix "oa" "ai-coder")
(evil-leader/set-key
  "oac" 'ai-coder-chat
  "oaa" 'ai-coder-ask
  "oae" 'ai-coder-explain-code
  "oaf" 'ai-coder-fix-code
  "oar" 'ai-coder-refactor
  "oat" 'ai-coder-generate-tests
  "oad" 'ai-coder-generate-docstring
  "oab" 'ai-coder-switch-backend
  "oak" 'ai-coder-clear-conversation)
```

Then use:
- `SPC oac` - Open chat
- `SPC oaa` - Ask question
- `SPC oae` - Explain code
- `SPC oaf` - Fix code
- `SPC oar` - Refactor code
- `SPC oat` - Generate tests
- `SPC oad` - Generate docs
- `SPC oab` - Switch backend
- `SPC oak` - Clear history

### Chat Mode

In chat mode (`*AI Coder Chat*` buffer):
- `RET` or `C-c C-c` - Send message
- `C-c C-k` - Clear conversation
- `C-c C-b` - Switch backend

## Configuration

### Backend Settings

```elisp
;; Ollama (Local)
(setq ai-coder-ollama-url "http://localhost:11434")
(setq ai-coder-ollama-model "qwen2.5-coder:latest")

;; Claude
(setq ai-coder-claude-model "claude-3-5-sonnet-20241022")

;; OpenAI
(setq ai-coder-openai-model "gpt-4")

;; Gemini
(setq ai-coder-gemini-model "gemini-1.5-pro")
```

### System Prompt

Customize the AI's behavior:
```elisp
(setq ai-coder-system-prompt
  "You are an expert C++ and Emacs Lisp programmer specializing in ROM hacking and game development. Provide detailed, well-commented code solutions.")
```

### Context Settings

```elisp
;; Include project context in requests
(setq ai-coder-include-project-context t)

;; Maximum lines of code context
(setq ai-coder-max-context-lines 100)
```

## Recommended Ollama Models

### For General Coding
- `qwen2.5-coder:latest` - Excellent all-around coding model
- `deepseek-coder:latest` - Strong code completion
- `codellama:latest` - Meta's code-focused Llama

### For Specific Tasks
- `qwen2.5-coder:32b` - Better quality, slower
- `starcoder2:latest` - Strong at multiple languages
- `magicoder:latest` - Good for code generation

Pull models with:
```bash
ollama pull qwen2.5-coder:latest
```

## Examples

### Example 1: Explain Code
```elisp
;; Select a function and run:
M-x ai-coder-explain-code
```

### Example 2: Generate Tests
```elisp
;; Select a function and run:
M-x ai-coder-generate-tests
```

### Example 3: Chat with Context
```elisp
;; Open chat:
M-x ai-coder-chat

;; Type: "How can I optimize this function for performance?"
;; Press RET
```

### Example 4: Fix Bug
```elisp
;; Select problematic code and run:
M-x ai-coder-fix-code
```

## Advanced Usage

### Per-Project Configuration

Create `.dir-locals.el` in your project root:
```elisp
((nil . ((ai-coder-system-prompt . "You are an expert in SNES ROM hacking using 65816 assembly.")
         (ai-coder-default-backend . ollama)
         (ai-coder-ollama-model . "qwen2.5-coder:32b"))))
```

### Custom Commands

Create your own AI-powered commands:
```elisp
(defun my-ai-add-error-handling ()
  "Add error handling to selected code."
  (interactive)
  (let ((code (buffer-substring-no-properties (region-beginning) (region-end))))
    (ai-coder-ask (format "Add comprehensive error handling to this code:\n\n```\n%s\n```" code))))
```

## Comparison with Other Tools

| Feature | emacs-ai-coder | gptel | copilot.el | aider |
|---------|---------------|-------|------------|-------|
| Local Models (Ollama) | ✅ | ❌ | ❌ | ✅ |
| Cloud Models | ✅ | ✅ | ❌ | ✅ |
| Code Context | ✅ | ✅ | ✅ | ✅ |
| Project Awareness | ✅ | ❌ | ✅ | ✅ |
| Multi-Backend | ✅ | ✅ | ❌ | ✅ |
| Native Emacs | ✅ | ✅ | ✅ | ❌ |
| Inline Completion | ❌ | ❌ | ✅ | ❌ |

## Troubleshooting

### Ollama Connection Issues
```bash
# Check if Ollama is running
ollama list

# Start Ollama
ollama serve
```

### API Key Issues
- Store API keys in environment variables:
```bash
export ANTHROPIC_API_KEY="your-key"
export OPENAI_API_KEY="your-key"
```

Then in Emacs:
```elisp
(setq ai-coder-claude-api-key (getenv "ANTHROPIC_API_KEY"))
(setq ai-coder-openai-api-key (getenv "OPENAI_API_KEY"))
```

### Response Not Showing
- Check `*Messages*` buffer for errors
- Try switching backends with `M-x ai-coder-switch-backend`
- Clear conversation history with `M-x ai-coder-clear-conversation`

## Roadmap

- [ ] Streaming responses
- [ ] Inline code completion
- [ ] Multi-file context
- [ ] Code diff view
- [ ] Apply changes directly to buffer
- [ ] Custom tool/function calling
- [ ] Agent-based workflows
- [ ] Integration with LSP
- [ ] Project-wide refactoring

## Contributing

Contributions welcome! Please open issues or PRs.

## License

MIT License

## Author

scawful

## Acknowledgments

- Inspired by ollama-code, claude-code, aider, and cursor
- Built for ROM hacking and game development workflows
