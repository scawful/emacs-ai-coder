#!/bin/bash

# Setup script for emacs-ai-coder

set -e

echo "🚀 Setting up Emacs AI Coder..."

# Check if Ollama is installed
if command -v ollama &> /dev/null; then
    echo "✅ Ollama is installed"

    # Check if Ollama is running
    if curl -s http://localhost:11434/api/tags &> /dev/null; then
        echo "✅ Ollama is running"
    else
        echo "⚠️  Ollama is not running. Starting Ollama..."
        ollama serve &
        sleep 2
    fi

    # Check for coding models
    echo "📦 Checking for coding models..."

    if ollama list | grep -q "qwen2.5-coder"; then
        echo "✅ qwen2.5-coder is installed"
    else
        echo "📥 Installing qwen2.5-coder (recommended)..."
        echo "   This will download ~4GB. Press Ctrl+C to cancel."
        sleep 2
        ollama pull qwen2.5-coder:latest
    fi

    echo ""
    echo "Available models:"
    ollama list | grep -E "coder|llama|gemma"

else
    echo "❌ Ollama is not installed"
    echo "   Install with: brew install ollama"
    echo "   Or visit: https://ollama.ai"
fi

echo ""
echo "🔧 Configuration options:"
echo ""
echo "1. For Ollama only (local, free):"
echo "   Add to scawful-config.el:"
echo "   (add-to-list 'load-path \"~/Code/emacs-ai-coder\")"
echo "   (require 'ai-coder-spacemacs)"
echo ""
echo "2. For cloud models (requires API keys):"
echo "   Add to ~/.zshrc or ~/.bashrc:"
echo "   export ANTHROPIC_API_KEY=\"sk-ant-...\""
echo "   export OPENAI_API_KEY=\"sk-...\""
echo "   export GEMINI_API_KEY=\"...\""
echo ""
echo "3. Add keybindings (automatic with ai-coder-spacemacs.el):"
echo "   SPC oac - Chat"
echo "   SPC oaa - Ask"
echo "   SPC oae - Explain code"
echo "   SPC oaf - Fix code"
echo ""
echo "📖 See README.md for full documentation"
echo "📝 See config-example.el for configuration examples"
echo ""
echo "✨ Setup complete! Reload Emacs (SPC f e R) to activate."
