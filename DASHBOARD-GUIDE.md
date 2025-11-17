# AI Coder Dashboard Guide

The AI Coder Dashboard is your mission control for AI-assisted development. It manages multiple conversation sessions, tracks contexts, and provides quick access to all AI features.

## Overview

Think of the dashboard as:
- **Session Manager**: Multiple concurrent AI conversations
- **Context Switcher**: Automatic project detection (YAZE, Oracle, C++)
- **Quick Launcher**: Fast access to common AI operations
- **History Tracker**: Bookmark and revisit important conversations

## Opening the Dashboard

```
SPC oaD
```

Or:
```
M-x ai-coder-dashboard-open
```

## Dashboard Layout

```
┌─────────────────────────────────────────────┐
│ AI Coder Dashboard                          │
├─────────────────────────────────────────────┤
│ Backend Status                              │
│   Backend: ollama                           │
│   Model: qwen2.5-coder:14b                 │
│   Status: ● Connected                       │
│                                             │
│ Current Context                             │
│   Context: yaze                             │
│   File: editor.cc                           │
│   Project: ~/Code/yaze/                     │
│                                             │
│ Sessions                                    │
│   ▶ yaze-session-1 [yaze] {ollama}         │
│   ★ oracle-sprites [oracle] {claude}        │
│     cpp-refactor [cpp] {ollama}            │
│                                             │
│ Quick Actions                               │
│   [New Session] [Explain Code] [Fix Code]  │
│   [Refactor]    [Generate Tests]           │
│                                             │
│ Keybindings                                 │
│   n - New        s - Switch      d - Delete│
│   b - Bookmark   B - Backend     c - Chat  │
│   r - Refresh    q - Quit        ? - Help  │
└─────────────────────────────────────────────┘
```

## Session Management

### Creating Sessions

**Quick create:**
```
n (in dashboard)
```

**Or from anywhere:**
```
SPC oan
```

Sessions are auto-named based on context:
- `yaze-session-1` - YAZE project
- `oracle-session-2` - Oracle project
- `cpp-session-1` - C++ file
- `general-session-1` - Other contexts

**Custom name:**
```
SPC oan → Enter custom name
```

### Session Features

Each session tracks:
- **Conversation history** - Full chat log
- **Project context** - YAZE, Oracle, C++, or general
- **Backend** - Ollama, Claude, GPT, or Gemini
- **Files** - Associated source files
- **Timestamps** - Created and modified times
- **Bookmark status** - Mark important sessions

### Switching Sessions

**From dashboard:**
```
s (then select session)
```

**Or:**
```
SPC oas
```

When you switch sessions:
- ✅ Conversation history restored
- ✅ Backend setting restored
- ✅ Context preserved
- ✅ Ready to continue where you left off

### Bookmarking Sessions

Mark important sessions for quick access:

**In dashboard:**
```
b
```

Bookmarked sessions show with ★ and appear at top of list.

### Deleting Sessions

**In dashboard:**
```
d (then select session)
```

Confirms before deleting. Session files are also removed from disk.

## Working with Sessions

### Typical Workflow

**1. Start a new coding task:**
```
SPC oaD          → Open dashboard
n                → New session (auto-named "yaze-session-1")
```

**2. Chat in the session:**
```
c (or RET)       → Open chat for current session
```

**3. Work on code:**
- Select code
- `SPC oae` - Explain
- `SPC oaf` - Fix bugs
- `SPC oar` - Refactor

All conversation stays in the current session!

**4. Switch to another task:**
```
SPC oaD          → Back to dashboard
s                → Switch to "oracle-session-1"
c                → Continue that conversation
```

**5. Bookmark important work:**
```
b                → Mark session as bookmarked
```

**6. Save progress:**
Sessions auto-save! They're stored in:
```
~/.emacs.d/ai-coder-sessions/
```

### Session Contexts

The dashboard auto-detects your context:

**YAZE Project:**
- Context: `yaze`
- System prompt: C++23, ImGui, SDL2, ROM hacking
- Works with: `SPC oY` commands

**Oracle of Secrets:**
- Context: `oracle`
- System prompt: 65816 assembly, Asar, ROM structure
- Works with: `SPC oO` commands

**C++ Development:**
- Context: `cpp`
- System prompt: Modern C++, CMake, best practices
- Works with: `SPC oC` commands

**General:**
- Context: `general`
- System prompt: General programming assistant
- Works with: All commands

## Quick Actions

Click buttons in dashboard or use keybindings:

| Action | Keybinding | Description |
|--------|-----------|-------------|
| New Session | `n` | Create session |
| Explain Code | `SPC oae` | Explain selection |
| Fix Code | `SPC oaf` | Debug and fix |
| Refactor | `SPC oar` | Improve code |
| Generate Tests | `SPC oat` | Create tests |

## Backend Management

### Switching Backends

**In dashboard:**
```
B
```

**Or:**
```
SPC oab
```

Choose: `ollama`, `claude`, `openai`, or `gemini`

The backend setting is saved per-session!

### Backend Status

Dashboard shows:
- Current backend
- Active model
- Connection status (for Ollama)

**Example:**
```
Backend: ollama
Model: qwen2.5-coder:14b
Status: ● Connected
```

## Advanced Usage

### Session Files

Sessions are saved as Emacs Lisp files:
```
~/.emacs.d/ai-coder-sessions/
├── yaze-session-1.el
├── oracle-sprites.el
└── cpp-refactor.el
```

### Manual Session Save

Sessions auto-save, but you can force save all:
```
M-x ai-coder-dashboard-save-all-sessions
```

### Loading Sessions

Sessions auto-load on startup. They persist across Emacs restarts.

### Multiple Projects Workflow

**Example: Working on both YAZE and Oracle**

1. **YAZE work:**
```
SPC oaD          → Dashboard
n                → New session (auto: yaze-session-1)
c                → Chat about C++ refactoring
```

2. **Switch to Oracle:**
```
SPC oaD          → Dashboard
n                → New session (auto: oracle-session-1)
c                → Chat about sprite assembly
```

3. **Later, resume YAZE:**
```
SPC oaD          → Dashboard
s                → Switch to "yaze-session-1"
c                → Continue previous conversation
```

Each session maintains its own:
- ✅ Conversation history
- ✅ Context understanding
- ✅ Backend preference

## Dashboard Keybindings

### In Dashboard Buffer

| Key | Command | Description |
|-----|---------|-------------|
| `n` | New session | Create new AI session |
| `s` | Switch session | Change to different session |
| `d` | Delete session | Remove session (confirms) |
| `b` | Bookmark | Toggle bookmark on current session |
| `B` | Switch backend | Change AI backend |
| `c` | Chat | Open chat for current session |
| `r` / `g` | Refresh | Refresh dashboard display |
| `q` | Quit | Close dashboard |
| `?` | Help | Show mode help |
| `RET` | Chat | Open chat (same as `c`) |

### Global Keybindings

| Key | Command | Description |
|-----|---------|-------------|
| `SPC oaD` | Dashboard | Open dashboard |
| `SPC oan` | New session | Create session from anywhere |
| `SPC oas` | Switch session | Switch without opening dashboard |

## Use Cases

### 1. Learning Codebase
**Scenario:** Understanding YAZE's ImGui integration

```
1. SPC oaD → n (create "yaze-imgui")
2. b (bookmark it)
3. c (chat)
4. Ask: "Explain how ImGui is integrated in YAZE"
5. Continue asking follow-up questions
6. All saved in this session for reference
```

### 2. Debugging Session
**Scenario:** Tracking down a ROM patching bug

```
1. SPC oaD → n (create "oracle-bug-fix")
2. c (chat)
3. Paste error → ask for analysis
4. Get fix suggestions
5. Test fixes
6. Document solution in same session
7. b (bookmark for future reference)
```

### 3. Feature Development
**Scenario:** Adding new editor to YAZE

```
1. SPC oaD → n ("yaze-music-editor")
2. b (bookmark)
3. Chat about architecture
4. Get code suggestions
5. Ask for test generation
6. All context preserved in one session
```

### 4. Multiple Backends
**Scenario:** Use fast local model for quick questions, Claude for complex

```
1. Quick questions:
   - Use ollama session (fast, free)
   - SPC oaD → current session → B → ollama

2. Complex refactoring:
   - Create new session → B → claude
   - Use for in-depth analysis
```

## Tips & Tricks

### 1. Session Naming
Use descriptive names for important sessions:
```
SPC oan → "sprite-animation-system"
```

### 2. Bookmark Strategy
Bookmark sessions you'll return to:
- Architecture discussions
- Bug investigations
- Learning sessions
- Complex refactorings

### 3. Context Switching
The dashboard auto-detects context, but you can override:
- Create session in YAZE project → auto gets `yaze` context
- Create session in Oracle → auto gets `oracle` context

### 4. Clean Up
Regularly delete old sessions:
```
SPC oaD → d (delete unused sessions)
```

### 5. Backend Per Task
Different backends for different tasks:
- Ollama: Quick questions, iterations
- Claude: Complex refactoring, architecture
- GPT-4: Documentation, explanations
- Gemini: Multi-file context

### 6. Hydra Menu
Quick access to everything:
```
SPC oaA → Hydra menu with all commands
```

## Troubleshooting

### Sessions Not Loading
```bash
# Check sessions directory
ls ~/.emacs.d/ai-coder-sessions/

# Manually load
M-x ai-coder-dashboard-init
```

### Session Lost Connection
If backend disconnects:
```
1. SPC oaD (open dashboard)
2. Check "Backend Status" section
3. If Ollama shows "○ Disconnected"
4. Restart: ollama serve
5. r (refresh dashboard)
```

### Can't Switch Session
Ensure session exists:
```
1. SPC oaD
2. Check sessions list
3. If empty → create new session (n)
```

### Dashboard Not Refreshing
```
r (in dashboard)
```

Or close and reopen:
```
q → SPC oaD
```

## Integration with Other Features

### With YAZE Workflow
```
1. SPC oaD → n ("yaze-editor-work")
2. SPC oYb (build YAZE)
3. If errors → SPC oaf (fix with AI)
4. Continue in same session
```

### With Oracle Workflow
```
1. SPC oaD → n ("oracle-sprite-ai")
2. SPC oOs (find sprite file)
3. SPC oae (explain with AI)
4. SPC oar (refactor assembly)
```

### With C++ Development
```
1. SPC oaD → n ("cpp-optimization")
2. SPC oCf (format code)
3. SPC oae (explain optimization)
4. SPC oat (generate tests)
```

## Summary

The AI Coder Dashboard is your command center:
- ✅ Manage multiple AI conversations
- ✅ Auto-detect project contexts
- ✅ Preserve conversation history
- ✅ Quick access to all AI features
- ✅ Bookmark important sessions
- ✅ Switch backends per session
- ✅ Auto-save everything

**Quick start:**
```
SPC oaD → n → c (Dashboard → New → Chat)
```

That's it! Start coding with AI assistance in organized sessions.
