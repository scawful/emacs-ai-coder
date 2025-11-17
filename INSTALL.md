# Quick Installation Guide

## 1. Run Setup Script

```bash
cd ~/Code/emacs-ai-coder
./setup.sh
```

This will:
- Check if Ollama is installed
- Install recommended coding models
- Show configuration instructions

## 2. Reload Spacemacs

In Emacs: `SPC f e R`

Or restart Emacs completely.

## 3. Test It Out

Try these commands:

```
SPC oac   → Open AI chat
SPC oaa   → Ask AI a question
```

## 4. Configure API Keys (Optional - for Cloud Models)

Add to `~/.zshrc` or `~/.bashrc`:

```bash
export ANTHROPIC_API_KEY="sk-ant-your-key-here"
export OPENAI_API_KEY="sk-your-key-here"
export GEMINI_API_KEY="your-key-here"
```

Then reload shell:
```bash
source ~/.zshrc
```

## 5. Switch Backends

In Emacs:
```
M-x ai-coder-switch-backend
```

Choose: ollama, claude, openai, or gemini

## Quick Start Examples

### Example 1: Explain Code
1. Open a file with code
2. Select a function
3. Press `SPC oae`

### Example 2: Chat
1. Press `SPC oac`
2. Type a question about your code
3. Press `RET`

### Example 3: Fix Bugs
1. Select problematic code
2. Press `SPC oaf`

## Troubleshooting

### Ollama not responding
```bash
# Check if running
ollama list

# Start it
ollama serve
```

### API key errors
Make sure environment variables are set:
```bash
echo $ANTHROPIC_API_KEY
```

### Commands not found
Make sure you reloaded Emacs after installation.

## What's Next?

- Read `README.md` for full documentation
- Check `config-example.el` for advanced configuration
- Create `.dir-locals.el` in your projects for custom prompts
- Try different Ollama models: `ollama pull deepseek-coder`

## Recommended Models

### Fast and Free (Ollama)
```bash
ollama pull qwen2.5-coder:latest  # Recommended
ollama pull deepseek-coder:latest # Alternative
```

### High Quality (Cloud - requires API key)
- Claude 3.5 Sonnet - Best for refactoring
- GPT-4 - Best for docs/explanations
- Gemini 1.5 Pro - Best for multi-file context

## Support

If you run into issues:
1. Check `*Messages*` buffer in Emacs
2. Try `M-x ai-coder-clear-conversation`
3. Switch backends with `M-x ai-coder-switch-backend`
4. Check Ollama logs: `ollama logs`
