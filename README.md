# CC AutoRenew 🚀

> Never miss a Claude Code renewal window again! Automatically maintains your 5-hour usage blocks with optional scheduled start times. Now includes **Work Scheduler** for resuming work after token limits!

## 🎯 Problems Solved

### Auto-Renewal Problem
Claude Code operates on a 5-hour subscription model that renews from your first message. If you:
- Start coding at 5pm (block runs 5pm-10pm)
- Don't use Claude again until 11:01pm
- Your next block runs 11pm-4am (missing an hour!)

**Session Burning Problem:** Starting the daemon at random times can waste precious hours of your block. If you want to code from 9am-2pm but start the daemon at 6am, you've burned 3 hours!

### Work Continuation Problem
When you hit token limits mid-task:
- You lose context and momentum
- Have to manually restart sessions 
- Forget to resume work at the right time
- Waste time recreating the working environment

**Solutions:** CC AutoRenew prevents both gaps AND provides work scheduling:
- 🚫 **Prevents Gaps** - Automatically starts new sessions when blocks expire
- ⏰ **Prevents Session Burning** - Schedule when monitoring begins (`--at "09:00"`) 
- 🎯 **Perfect Timing** - Start your 5-hour block exactly when you need it
- 💼 **Work Continuity** - Resume work automatically at specified times with context
- 🎛️ **Model Selection** - Choose the right Claude model for each task

## ✨ Features

### Auto-Renewal Features
- 🔄 **Automatic Renewal** - Starts Claude sessions exactly when needed
- ⏰ **Scheduled Start Times** - Set when daemon begins monitoring (`--at "09:00"`)
- 🛑 **Scheduled Stop Times** - Set when daemon stops monitoring (`--stop "17:00"`)
- 🌅 **Daily Auto-Restart** - Automatically resumes next day at start time
- 📊 **Smart Monitoring** - Integrates with [ccusage](https://github.com/ryoppippi/ccusage) for accurate timing
- 🎯 **Intelligent Scheduling** - Checks more frequently as renewal approaches
- 📝 **Detailed Logging** - Track all renewal activities with WAITING/ACTIVE/STOPPED states
- 📊 **Live Dashboard** - Real-time monitoring with progress bars and renewal schedules
- 💬 **Custom Messages** - Use `--message` to send contextual renewal messages instead of generic greetings
- 🛡️ **Failsafe Design** - Multiple fallback mechanisms and prevents renewals near stop time
- ⚡ **Clock-only Mode** - Use `--disableccusage` flag to bypass ccusage entirely

### 🆕 Work Scheduler Features
- 💼 **Scheduled Work Execution** - Execute Claude Code at specific times and directories
- 🎛️ **Model Selection** - Choose from 4-sonnet, 4-opus, 4-haiku, 3.5-sonnet, 3.5-haiku
- 📂 **Directory Control** - Work in any project directory with full path support
- 💬 **Context Commands** - Send specific commands to resume work exactly where you left off
- 📋 **Command Templates** - Save and reuse common work commands
- ⚙️ **Configuration Management** - Create, update, and manage work configurations
- 🔄 **Integration** - Seamlessly integrated with existing daemon manager
- 🖥️ **Cross-platform** - Works on macOS and Linux

## 🚀 Quick Start

```bash
# Clone the repository
git clone https://github.com/aniketkarne/CCAutoRenew.git
cd CCAutoRenew

# Make scripts executable
chmod +x *.sh

# Interactive setup (recommended)
./setup-claude-cron.sh

# AUTO-RENEWAL MODE (original functionality)
./claude-daemon-manager.sh start
./claude-daemon-manager.sh start --at "09:00"  # with start time
./claude-daemon-manager.sh start --at "09:00" --stop "17:00"  # with start/stop times
./claude-daemon-manager.sh start --message "continue working on my project"  # with custom message

# 🆕 WORK SCHEDULER MODE (new functionality)
# Resume work at specific time and directory
./claude-daemon-manager.sh start --work --at "09:00" --dir ~/myproject --model 4-sonnet --command "continue working on the authentication feature"

# Execute immediately in current directory
./claude-daemon-manager.sh start --work --dir . --model 4-sonnet --command "help me debug the current issue"

# See all examples
./examples-work-scheduler.sh
```

That's it! The daemon will now run in the background and automatically renew your Claude sessions OR execute scheduled work sessions.

## 📋 Prerequisites

- [Claude CLI](https://www.anthropic.com/claude-code) installed and authenticated
- Bash 4.0+ (pre-installed on macOS/Linux)
- (Optional) [ccusage](https://github.com/ryoppippi/ccusage) for precise timing

## 🔧 Installation

### 1. Install Claude CLI

First, ensure you have Claude Code installed:
```bash
# Follow the official installation guide
    # https://www.anthropic.com/claude-code
```

### 2. Install ccusage (Optional but Recommended)

For accurate renewal timing:
```bash
# Option 1: Global install
npm install -g ccusage

# Option 2: Use without installing
npx ccusage@latest
bunx ccusage
```

### 3. Setup CC AutoRenew

```bash
# Clone this repository
git clone https://github.com/aniketkarne/CCAutoRenew.git
cd cc-autorenew

# Make all scripts executable
chmod +x *.sh

# Test your setup
./test-claude-renewal.sh
```

## 📖 Usage

### Auto-Renewal Daemon (Original Functionality)

```bash
# Start the auto-renewal daemon
./claude-daemon-manager.sh start

# Start with scheduled activation time
./claude-daemon-manager.sh start --at "09:00"
./claude-daemon-manager.sh start --at "2025-01-28 14:30"

# Start with both start and stop times
./claude-daemon-manager.sh start --at "09:00" --stop "17:00"
./claude-daemon-manager.sh start --at "2025-01-28 09:00" --stop "2025-01-28 17:00"

# Start with clock-only mode (bypass ccusage entirely)
./claude-daemon-manager.sh start --at "09:00" --stop "17:00" --disableccusage

# Start with custom renewal message (useful for context continuity)
./claude-daemon-manager.sh start --message "continue working on the React feature"
./claude-daemon-manager.sh start --at "09:00" --message "resume our Python project"

# Check daemon status
./claude-daemon-manager.sh status

# Live dashboard with real-time updates
./claude-daemon-manager.sh dash

# View logs
./claude-daemon-manager.sh logs

# Follow logs in real-time
./claude-daemon-manager.sh logs -f

# Stop the daemon
./claude-daemon-manager.sh stop

# Restart the daemon (with same start/stop times if previously set)
./claude-daemon-manager.sh restart
./claude-daemon-manager.sh restart --at "10:00"  # new start time
./claude-daemon-manager.sh restart --at "09:00" --stop "17:00"  # new schedule
```

### Live Dashboard 📊

The new live dashboard provides real-time monitoring of your Claude renewal status:

```bash
# Launch the interactive dashboard
./claude-daemon-manager.sh dash
```

**Dashboard Features:**
- 🔧 **Daemon Status** - Current state (WAITING/ACTIVE/STOPPED) with PID and timing details
- ⏱️ **Progress Bar** - Visual progress showing time until next renewal reset (color-coded)
- 📅 **Today's Plan** - Estimated renewal trigger times throughout the day
- 📝 **Live Activity** - Real-time log entries and recent daemon actions
- 🔄 **Auto-Updates** - Refreshes every minute automatically
- 🎯 **Smart Layout** - Clean interface with clear sections and formatting

**Progress Bar Colors:**
- 🟢 **Green** - More than 1 hour remaining
- 🟡 **Yellow** - 30-60 minutes remaining  
- 🔴 **Red** - Less than 30 minutes remaining

**Usage:**
- Press **Ctrl+C** to exit the dashboard
- Dashboard updates automatically every 60 seconds
- Works only when daemon is running
- Shows "No renewal tracking" when no activity file exists

Example dashboard output:
```
╔══════════════════════════════════════════════════════════════════════════════╗
║                    Claude Auto-Renewal Dashboard                            ║
║                   Wednesday, August 06, 2025 - 16:54:07                   ║
╚══════════════════════════════════════════════════════════════════════════════╝

🔧 DAEMON STATUS:
  PID: 12345
  Status: ✅ ACTIVE - Auto-renewal monitoring enabled

⏱️  TIME TO NEXT RESET:
  ████████████████████████░░░░░░░░░░░░░░░░ 60% (1h 59m remaining)
  Next renewal at: 18:53

📅 TODAY'S RENEWAL PLAN:
  • 18:53 (NEXT)
  • 23:53

📝 RECENT ACTIVITY:
  [2025-08-06 16:53:20] Renewal successful!
  [2025-08-06 16:53:10] Starting Claude session for renewal...
```

### How It Works

1. **Monitors** your Claude usage using ccusage (or time-based fallback)
2. **Detects** when your 5-hour block is about to expire
3. **Waits** until just after expiration (within scheduled hours)
4. **Starts** a minimal Claude session (custom message or random greeting)
5. **Stops** monitoring at configured stop time
6. **Automatically restarts** the next day at start time
7. **Logs** all activities for transparency

### Custom Renewal Messages 💬

**Default Behavior (without --message):** The daemon automatically sends random greetings ("hi", "hello", "hey there", "good day", "greetings", "howdy", "what's up", "salutations") when renewing sessions. This is the original behavior and requires no configuration.

**Custom Messages (with --message):** You can optionally specify a custom message to maintain context when resuming work after rate limits:

```bash
# Use custom message for renewals
./claude-daemon-manager.sh start --message "continue working on the React feature"

# Combine with other options
./claude-daemon-manager.sh start --at "09:00" --stop "17:00" --message "resume our database optimization"

# The message persists across daemon restarts
./claude-daemon-manager.sh restart  # Still uses the previous custom message

# Clear custom message (return to random greetings)
./claude-daemon-manager.sh restart  # Without --message flag
```

**Why use custom messages?**
- **Context Continuity**: When rate-limited mid-task, resume with relevant context
- **Project Tracking**: Include project name for better session organization
- **Task Resumption**: Specify what you were working on before the limit
- **Better History**: More meaningful renewal entries in your Claude history

**Example scenarios:**
- Working on a feature: `--message "continue implementing the auth system"`
- Debugging session: `--message "resume debugging the memory leak issue"`
- Learning session: `--message "continue the Python tutorial"`
- Code review: `--message "resume reviewing the pull request"`

### Clock-only Mode

By default, the daemon uses [ccusage](https://github.com/ryoppippi/ccusage) for accurate timing information.
However, you can bypass ccusage entirely and rely solely on clock-based timing:

```bash
# Start with clock-only mode
./claude-daemon-manager.sh start --at "09:00" --stop "17:00" --disableccusage
```

When `--disableccusage` is used:
- 🚫 **No ccusage dependency** - Works without ccusage installed
- ⏰ **Clock-based timing** - Relies on 5-hour intervals from last activity
- 📝 **Clear logging** - Shows "⚠️ ccusage DISABLED - Using clock-based timing only"
- 🎯 **Same functionality** - All scheduling features still work

This mode is useful when:
- You don't want to install ccusage
- ccusage is causing issues on your system
- You prefer simpler time-based renewal checking
- You're in a restricted environment where ccusage can't run

### 🆕 Work Scheduler Mode 💼

The Work Scheduler allows you to execute Claude Code sessions at specific times and directories with custom commands and model selection. Perfect for resuming work after hitting token limits!

#### Basic Work Scheduling

```bash
# Execute immediately in current directory
./claude-daemon-manager.sh start --work --dir . --model 4-sonnet --command "continue working on the feature"

# Schedule for specific time
./claude-daemon-manager.sh start --work --at "09:00" --dir ~/myproject --model 4-sonnet --command "resume debugging the login issue"

# Specific date and time
./claude-daemon-manager.sh start --work --at "2025-01-29 14:30" --dir /path/to/project --model 4-opus --command "continue implementing the API"
```

#### Work Configuration Management

```bash
# Create work configuration for later use
./claude-work-config.sh create ~/myproject 4-sonnet "continue working on authentication" "09:00"

# Use existing configuration
./claude-daemon-manager.sh start --work

# Show current configuration
./claude-work-config.sh show

# Update configuration
./claude-work-config.sh update model 4-opus
./claude-work-config.sh update directory ~/newproject
./claude-work-config.sh update command "new task description"
```

#### Command Templates

```bash
# Create reusable command templates
./claude-work-config.sh template "debug-session" "help me debug the current issue step by step"
./claude-work-config.sh template "code-review" "please review the recent changes and suggest improvements"
./claude-work-config.sh template "continue-feature" "continue working on the feature we were developing"

# List templates
./claude-work-config.sh templates

# Use template in configuration
COMMAND=$(./claude-work-config.sh template "debug-session")
./claude-work-config.sh create ~/project 4-sonnet "$COMMAND"
```

#### Available Models

- **4-sonnet** - Claude 3.5 Sonnet (recommended for coding)
- **4-opus** - Claude 3 Opus (most capable, slower)
- **4-haiku** - Claude 3 Haiku (fastest, good for simple tasks)
- **3.5-sonnet** - Claude 3.5 Sonnet
- **3.5-haiku** - Claude 3 Haiku

#### Real-World Examples

```bash
# Daily morning coding session
./claude-daemon-manager.sh start --work --at "09:00" --dir ~/workspace --model 4-sonnet --command "Good morning! Continue working on yesterday's feature implementation"

# Resume after lunch break
./claude-daemon-manager.sh start --work --at "13:00" --dir ~/project --model 4-sonnet --command "Resume the debugging session from this morning"

# Token limit recovery (schedule for when tokens reset)
./claude-daemon-manager.sh start --work --at "$(date -d '+5 hours' '+%H:%M')" --dir $PWD --model 4-sonnet --command "Continue from where we left off due to token limit"

# Different projects at different times
./claude-daemon-manager.sh start --work --at "09:00" --dir ~/work-project --model 4-sonnet --command "Work on client project"
# (After stopping the first)
./claude-daemon-manager.sh start --work --at "17:00" --dir ~/personal-project --model 4-haiku --command "Work on personal side project"
```

#### See All Examples

```bash
# View comprehensive examples and usage patterns
./examples-work-scheduler.sh

# Run interactive demo
./examples-work-scheduler.sh demo
```

### 💡 Avoid Session Burning

**Problem:** Starting daemon at wrong time wastes your 5-hour block
```bash
# BAD: Start daemon at 6am but want to code 9am-2pm = 3 hours wasted!
./claude-daemon-manager.sh start

# GOOD: Schedule daemon to start monitoring at 9am
./claude-daemon-manager.sh start --at "09:00"
# Your 5-hour block: 9am-2pm (perfect timing!)

# BETTER: Schedule both start and stop times for daily work schedule
./claude-daemon-manager.sh start --at "09:00" --stop "17:00"
# Monitors 9am-5pm, stops automatically, resumes next day at 9am
```

**Use Cases:**
- 🌅 **Morning Coder**: `--at "09:00"` for 9am-2pm coding sessions
- 🌙 **Night Owl**: `--at "18:00"` for 6pm-11pm evening coding
- 🏢 **Work Schedule**: `--at "09:00" --stop "17:00"` for 9am-5pm daily monitoring
- 🎯 **Focused Sessions**: `--at "14:00" --stop "19:00"` for afternoon coding blocks
- 📅 **Planned Session**: `--at "2025-01-28 14:30"` for specific date/time
- 💬 **Context Preservation**: `--message "continue React feature"` to maintain work context
- ⚡ **Clock-only Mode**: `--at "09:00" --stop "17:00" --disableccusage` to bypass ccusage

### Monitoring Schedule

The daemon adjusts its checking frequency based on time remaining:
- **Normal**: Every 10 minutes
- **< 30 minutes**: Every 2 minutes  
- **< 5 minutes**: Every 30 seconds
- **After renewal**: 5-minute cooldown

## 🧪 Testing

Run the test suite to verify everything is working:

```bash
# Quick test (< 1 minute)
./test-quick.sh

# Comprehensive test suite (includes start-time feature)
./test-start-time-feature.sh

# 🆕 Work scheduler feature test
./test-work-feature.sh

# Legacy comprehensive test
./test-claude-renewal.sh
```

The comprehensive test suites include:
- ✅ Start-time functionality validation
- ✅ Daemon status with scheduling
- ✅ File management and cleanup
- ✅ Integration tests with real timing
- ✅ All existing functionality tests
- ✅ **NEW:** Work scheduler functionality
- ✅ **NEW:** Configuration management
- ✅ **NEW:** Model validation
- ✅ **NEW:** Template system

## 📁 Project Structure

```
cc-autorenew/
├── claude-daemon-manager.sh      # Main control script (enhanced with work mode)
├── claude-auto-renew-daemon.sh   # Core auto-renewal daemon process
├── claude-auto-renew-advanced.sh # Standalone renewal script
├── claude-auto-renew.sh          # Basic renewal script
├── 🆕 claude-work-executor.sh    # Work scheduler execution engine
├── 🆕 claude-work-config.sh      # Work configuration management
├── setup-claude-cron.sh          # Interactive setup (daemon/cron)
├── test-start-time-feature.sh    # Comprehensive test suite
├── test-claude-renewal.sh        # Legacy comprehensive test
├── test-quick.sh                 # Quick validation test
├── 🆕 test-work-feature.sh       # Work scheduler feature tests
├── 🆕 examples-work-scheduler.sh # Usage examples and interactive demo
└── README.md                     # This file
```

## 🔍 Logs and Debugging

Logs are stored in your home directory:

### Auto-Renewal Logs
- `~/.claude-auto-renew-daemon.log` - Main daemon activity
- `~/.claude-last-activity` - Timestamp of last renewal

### 🆕 Work Scheduler Logs
- `~/.claude-work-executor.log` - Work execution activity
- `~/.claude-work-config.json` - Current work configuration
- `~/.claude-work-templates/` - Directory for command templates

View recent activity:
```bash
# Auto-renewal logs
tail -50 ~/.claude-auto-renew-daemon.log
tail -f ~/.claude-auto-renew-daemon.log

# 🆕 Work scheduler logs  
tail -50 ~/.claude-work-executor.log
tail -f ~/.claude-work-executor.log

# Using daemon manager (recommended)
./claude-daemon-manager.sh logs      # Recent logs
./claude-daemon-manager.sh logs -f   # Follow logs
```

## ⚙️ Configuration

The daemon uses smart defaults, but you can modify behavior by editing `claude-auto-renew-daemon.sh`:

```bash
# Adjust check intervals (in seconds)
- Normal: 600 (10 minutes)
- Approaching: 120 (2 minutes)  
- Imminent: 30 (30 seconds)
```

## 🐛 Troubleshooting

### Daemon won't start
```bash
# Check if already running
./claude-daemon-manager.sh status

# Check logs for errors
tail -20 ~/.claude-auto-renew-daemon.log
```

### ccusage not working
```bash
# Test ccusage directly
ccusage blocks

# The daemon will fall back to time-based checking automatically
# Or use --disableccusage flag to bypass ccusage entirely
```

### Clock-only mode verification
```bash
# Check logs for clock-only mode confirmation
grep "ccusage DISABLED" ~/.claude-auto-renew-daemon.log

# Should show: "⚠️ ccusage DISABLED - Using clock-based timing only"
```

### Claude command fails
```bash
# Verify Claude CLI is installed
which claude

# Test Claude directly
echo "hi" | claude
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### 📄 Attribution Guidelines

When forking or redistributing this project, please:
- Keep original attribution in README acknowledgments
- Maintain the MIT License and copyright notice
- Add your own contributions to the acknowledgments section
- Follow standard open source attribution practices

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

### 👨‍💻 Original Author
- **Aniket Karne** - [@aniketkarne](https://github.com/aniketkarne) - Original concept, core development, and start-time scheduling feature

### 🛠️ Dependencies & Tools
- [ccusage](https://github.com/ryoppippi/ccusage) by @ryoppippi for accurate usage tracking
- Claude Code team for the amazing coding assistant

### 🌟 Community
- Community feedback and contributions
- Open source contributors and testers

## 💡 Tips

- Use `claude-daemon-manager.sh dash` for real-time monitoring with visual progress
- Run `claude-daemon-manager.sh status` regularly to ensure the daemon is active
- Check logs after updates to verify renewals are working
- The dashboard shows estimated renewal times for the entire day
- Progress bar changes color as renewal approaches (green → yellow → red)
- The daemon is lightweight - uses minimal resources while running
- Can be added to system startup for automatic launch

---

Made with ❤️ for the Claude Code community