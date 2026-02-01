# LocalAgentStudio

A lightweight, personal-use macOS desktop app that functions as a Cursor-style AI coding agent. Inspect any project, describe tasks in natural language, and let AI handle the heavy lifting—with full control over changes.

## 🎯 Features

- **Project Detection**: Automatically detects iOS, macOS, Web, Python, Rust, Go, and more
- **Natural Language Tasks**: Describe what you want in plain English
- **AI-Powered Planning**: Creates execution plans before making changes
- **Safe Changes**: Preview diffs before applying, with automatic backups
- **Build Loop Integration**: Automatically fixes build errors through iteration
- **Multiple AI Providers**: OpenAI, Google Gemini, and Anthropic Claude
- **Intelligent Routing**: Automatically selects the best provider for each task

## 📋 Requirements

- **macOS 14.0** (Sonoma) or later
- **Xcode 15.0** or later
- **Swift 5.10** or later
- At least one AI API key (OpenAI, Gemini, or Claude)

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/LocalAgentStudio.git
cd LocalAgentStudio
```

### 2. Configure API Keys

```bash
# Copy the example configuration
cp .env.example .env

# Edit .env and add your API keys
nano .env
```

Add your API keys:

```env
OPENAI_API_KEY=sk-your-openai-key
GEMINI_API_KEY=AIza-your-gemini-key
ANTHROPIC_API_KEY=sk-ant-your-claude-key
```

### 3. Build the Project

```bash
# Open in Xcode
open Package.swift

# Or build from command line
swift build -c release
```

### 4. Run the App

```bash
swift run LocalAgentStudio
```

Or run from Xcode:
- Select `LocalAgentStudio` scheme
- Press Cmd+R to build and run

## 💻 Usage Examples

### Example 1: Fix Build Errors

1. Open the app and select your Xcode project
2. Type: `Fix all build errors`
3. The agent will:
   - Analyze build output
   - Identify errors
   - Propose fixes with diffs
   - Apply changes after approval
   - Re-run build to verify

### Example 2: Add a Feature

1. Select your iOS project
2. Type: `Add a Settings screen with dark mode toggle, using MVVM, stored in UserDefaults`
3. The agent will:
   - Create execution plan
   - Generate SwiftUI views
   - Create ViewModel
   - Show diffs for each file
   - Apply approved changes

### Example 3: Create a New Project

1. From the main view, select "Create New Project"
2. Type: `Create a Next.js project with TypeScript, Tailwind CSS, and Auth0 integration`
3. The agent will:
   - Prepare the project creation command
   - Show what will be installed
   - Create the project after approval
   - Configure auth setup

## 🔒 Safety Features

### Command Approval

- Dangerous commands (rm -rf, sudo, etc.) are blocked
- Build and test commands require explicit approval
- Safe commands (git status, ls, etc.) run without prompting

### Automatic Backups

- Every change operation creates an automatic backup
- For git repos: Uses `git stash`
- For non-git: Creates .zip backups
- One-click undo available at any time

### Diff Preview

- All changes shown as unified diffs before applying
- File paths, line numbers, and context visible
- Can review and skip individual changes

## 🧠 AI Providers

### OpenAI
- **Strong Model**: gpt-4o (planning, generation)
- **Fast Model**: gpt-4o-mini (summaries)
- **Reasoning Model**: o3-mini (complex logic)

### Google Gemini
- **Strong Model**: gemini-2.5-pro-preview-05-06
- **Fast Model**: gemini-2.5-flash-preview-05-20

### Anthropic Claude
- **Strong Model**: claude-sonnet-4-20250514
- **Fast Model**: claude-haiku-4-5-20251001

### Intelligent Routing

The app automatically selects providers based on task:

| Task Type | Preferred | Fallback |
|-----------|-----------|----------|
| Planning | Gemini | OpenAI |
| Code Generation | OpenAI | Claude |
| Code Review | Claude | Gemini |
| Bug Fixing | OpenAI | Gemini |
| Summaries | OpenAI | Gemini |
| Complex Reasoning | o3-mini | Claude |

## 📁 Project Structure

```
LocalAgentStudio/
├── Sources/LocalAgentStudio/
│   ├── App/                 # Main app entry
│   ├── Features/            # SwiftUI views
│   ├── Domain/              # Business logic & models
│   ├── Infrastructure/      # AI, tools, safety
│   └── Shared/              # Extensions & utilities
├── Tests/                   # Unit tests
├── Package.swift            # Swift Package definition
├── .env.example             # Configuration template
└── README.md
```

## 🛠 Supported Project Types

- **iOS**: SwiftUI, UIKit (Xcode)
- **macOS**: SwiftUI, AppKit (Xcode)
- **Swift**: Swift Package Manager
- **Web**: Next.js, React, Vue, Node.js, Express
- **Backend**: NestJS, FastAPI, Django
- **Systems**: Rust, Go, C++
- **Others**: Python, Ruby, Java

## ⚙️ Advanced Configuration

### Environment Variables

```env
# AI Routing
AI_ROUTING_MODE=auto                    # auto, manual, or force provider

# Behavior
MAX_ITERATIONS=6                        # Max build-fix loops
COMMAND_TIMEOUT_SECONDS=300             # Command execution timeout
REQUIRE_APPROVAL_FOR=all                # all, dangerous, none
AUTO_BACKUP_ENABLED=true                # Create backups before changes
```

### Entitlements

The app runs without sandbox restrictions to allow:
- Full file system access
- Process execution
- Network requests

This is necessary for project manipulation and command execution.

## 🧪 Testing

```bash
# Run all tests
swift test

# Run specific test
swift test --filter TestName

# With verbose output
swift test -v
```

## 📖 Contributing

Contributions welcome! Areas for improvement:
- Additional project type detection
- Better diff merging
- Streaming response rendering
- Chat history persistence
- Code search integration
- Diagnostic tools

## 🐛 Troubleshooting

### "API Keys Not Configured"

Ensure your `.env` file is in one of these locations:
- App bundle root
- `~/Library/Application Support/LocalAgentStudio/.env`

### "Provider Not Configured"

Verify your API keys are correct:
- OpenAI: Keys start with `sk-`
- Gemini: Keys start with `AIza`
- Claude: Keys start with `sk-ant-`

### Command Execution Failures

Some commands require approval. Check:
- Safety settings in app preferences
- Command is not in blocked list
- Working directory is within project

## 📝 License

MIT License - See LICENSE file for details

## 🤝 Support

- **Issues**: [GitHub Issues](https://github.com/anthropics/claude-code/issues)
- **Documentation**: Check the wiki
- **Discord**: Join our community

## 🎓 Learning Resources

- [Claude Code CLI](https://github.com/anthropics/claude-code)
- [Claude API Docs](https://docs.anthropic.com)
- [OpenAI API Reference](https://platform.openai.com/docs)
- [Google Gemini Docs](https://ai.google.dev)

---

Built with Swift, SwiftUI, and AI. Made for developers, by developers.
